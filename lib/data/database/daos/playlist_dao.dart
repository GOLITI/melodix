import 'package:drift/drift.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/playlist_tracks.dart';
import 'package:melodix/data/database/tables/playlists.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';

part 'playlist_dao.g.dart';

/// Playlists (`playlists`, `playlist_tracks`) et playlists système.
///
/// Uniquement des API typées de drift : toutes les valeurs sont passées en
/// paramètres liés. Un morceau supprimé de la bibliothèque disparaît des
/// playlists (cascade) ; les positions restantes gardent leur ordre.
@DriftAccessor(tables: [Playlists, PlaylistTracks, Tracks, Artists, Albums])
class PlaylistDao extends DatabaseAccessor<AppDatabase>
    with _$PlaylistDaoMixin {
  PlaylistDao(super.attachedDatabase);

  /// Nombre maximal de valeurs par clause `IN`.
  static const int _chunkSize = 500;

  // ---------------------------------------------------------------- Lecture

  /// Playlists et agrégats en une seule requête : chaque ligne est une
  /// entrée (ou la playlist seule si elle est vide), dans l'ordre.
  Stream<List<Playlist>> _watch({int? playlistId}) {
    final query =
        select(playlists).join([
          leftOuterJoin(
            playlistTracks,
            playlistTracks.playlistId.equalsExp(playlists.id),
          ),
          leftOuterJoin(tracks, tracks.id.equalsExp(playlistTracks.trackId)),
          leftOuterJoin(albums, albums.id.equalsExp(tracks.albumId)),
        ])..orderBy([
          OrderingTerm.asc(playlists.name.collate(Collate.noCase)),
          OrderingTerm.asc(playlists.id),
          OrderingTerm.asc(playlistTracks.position),
        ]);
    if (playlistId != null) {
      query.where(playlists.id.equals(playlistId));
    }
    return query.watch().map(_aggregate);
  }

  List<Playlist> _aggregate(List<TypedResult> rows) {
    final builders = <int, _PlaylistBuilder>{};
    for (final row in rows) {
      final playlist = row.readTable(playlists);
      final builder = builders.putIfAbsent(
        playlist.id,
        () => _PlaylistBuilder(playlist),
      );
      final track = row.readTableOrNull(tracks);
      if (track != null && !track.isHidden) {
        builder.add(track, row.readTableOrNull(albums));
      }
    }
    return [for (final builder in builders.values) builder.build()];
  }

  Stream<List<Playlist>> watchPlaylists() => _watch();

  Stream<Playlist?> watchPlaylist(int playlistId) =>
      _watch(playlistId: playlistId).map((list) => list.firstOrNull);

  Stream<List<PlaylistEntry>> watchEntries(int playlistId) =>
      (select(playlistTracks).join([
              innerJoin(tracks, tracks.id.equalsExp(playlistTracks.trackId)),
              innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
              innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
            ])
            ..where(
              playlistTracks.playlistId.equals(playlistId) &
                  tracks.isHidden.equals(false),
            )
            ..orderBy([OrderingTerm.asc(playlistTracks.position)]))
          .map(
            (row) => PlaylistEntry(
              position: row.readTable(playlistTracks).position,
              track: LibraryMappers.track(
                row.readTable(tracks),
                row.readTable(artists),
                row.readTable(albums),
              ),
            ),
          )
          .watch();

  Stream<List<Track>> watchRecentlyAdded(int limit) =>
      (select(tracks).join([
              innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
              innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
            ])
            ..where(tracks.isHidden.equals(false))
            ..orderBy([
              OrderingTerm.desc(tracks.dateAdded),
              OrderingTerm.asc(tracks.titleNormalized),
              OrderingTerm.asc(tracks.id),
            ])
            ..limit(limit))
          .map(
            (row) => LibraryMappers.track(
              row.readTable(tracks),
              row.readTable(artists),
              row.readTable(albums),
            ),
          )
          .watch();

  Future<Set<int>> presentTrackIds(int playlistId, Iterable<int> trackIds) =>
      transaction(() async {
        final ids = trackIds.toSet().toList();
        final present = <int>{};
        for (var start = 0; start < ids.length; start += _chunkSize) {
          final chunk = ids.sublist(
            start,
            (start + _chunkSize).clamp(0, ids.length),
          );
          final query = selectOnly(playlistTracks, distinct: true)
            ..addColumns([playlistTracks.trackId])
            ..where(
              playlistTracks.playlistId.equals(playlistId) &
                  playlistTracks.trackId.isIn(chunk),
            );
          present.addAll(
            await query.map((row) => row.read(playlistTracks.trackId)!).get(),
          );
        }
        return present;
      });

  // -------------------------------------------------------------- Écriture

  Future<int> create(String name, DateTime now) => into(playlists).insert(
    PlaylistsCompanion.insert(name: name, createdAt: now, updatedAt: now),
  );

  Future<void> rename(int playlistId, String name, DateTime now) =>
      (update(playlists)..where((row) => row.id.equals(playlistId))).write(
        PlaylistsCompanion(name: Value(name), updatedAt: Value(now)),
      );

  Future<void> deletePlaylist(int playlistId) =>
      (delete(playlists)..where((row) => row.id.equals(playlistId))).go();

  Future<void> addTracks(int playlistId, List<int> trackIds, DateTime now) =>
      transaction(() async {
        final maxPosition = playlistTracks.position.max();
        final last =
            await (selectOnly(playlistTracks)
                  ..addColumns([maxPosition])
                  ..where(playlistTracks.playlistId.equals(playlistId)))
                .map((row) => row.read(maxPosition))
                .getSingle();
        final start = (last ?? -1) + 1;
        await batch(
          (batch) => batch.insertAll(playlistTracks, [
            for (final (index, trackId) in trackIds.indexed)
              PlaylistTracksCompanion.insert(
                playlistId: playlistId,
                trackId: trackId,
                position: start + index,
                addedAt: now,
              ),
          ]),
        );
        await _touch(playlistId, now);
      });

  Future<void> removeEntry(int playlistId, int position, DateTime now) =>
      transaction(() async {
        await (delete(playlistTracks)..where(
              (row) =>
                  row.playlistId.equals(playlistId) &
                  row.position.equals(position),
            ))
            .go();
        await _touch(playlistId, now);
      });

  /// Réécrit toutes les positions (0, 1, 2…) dans une transaction. Refuse
  /// un ordre qui ne contient pas exactement les positions actuelles.
  Future<void> reorder(int playlistId, List<int> positions, DateTime now) =>
      transaction(() async {
        final entries = {
          for (final entry in await (select(
            playlistTracks,
          )..where((row) => row.playlistId.equals(playlistId))).get())
            entry.position: entry,
        };
        if (positions.length != entries.length ||
            !positions.every(entries.containsKey) ||
            positions.toSet().length != positions.length) {
          throw const ValidationFailure('Ordre de playlist incohérent');
        }
        await (delete(
          playlistTracks,
        )..where((row) => row.playlistId.equals(playlistId))).go();
        await batch(
          (batch) => batch.insertAll(playlistTracks, [
            for (final (index, position) in positions.indexed)
              entries[position]!.copyWith(position: index),
          ]),
        );
        await _touch(playlistId, now);
      });

  Future<void> _touch(int playlistId, DateTime now) =>
      (update(playlists)..where((row) => row.id.equals(playlistId))).write(
        PlaylistsCompanion(updatedAt: Value(now)),
      );
}

/// Agrège les entrées d'une playlist en lisant les lignes dans l'ordre.
final class _PlaylistBuilder {
  _PlaylistBuilder(this._row);

  final PlaylistRow _row;
  var _count = 0;
  var _durationMs = 0;
  final Set<int> _albums = {};
  final List<String?> _artwork = [];

  void add(TrackRow track, AlbumRow? album) {
    _count++;
    _durationMs += track.durationMs;
    if (_artwork.length < Playlist.mosaicSize && _albums.add(track.albumId)) {
      _artwork.add(album?.artworkPath);
    }
  }

  Playlist build() => Playlist(
    id: _row.id,
    name: _row.name,
    trackCount: _count,
    totalDuration: Duration(milliseconds: _durationMs),
    artworkPaths: List.unmodifiable(_artwork),
    updatedAt: _row.updatedAt,
  );
}
