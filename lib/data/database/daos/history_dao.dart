import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/play_history.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';

part 'history_dao.g.dart';

/// Historique d'écoute (`play_history`) et playlists système qui en
/// découlent, calculées par requêtes agrégées.
///
/// Uniquement des API typées de drift : toutes les valeurs sont passées en
/// paramètres liés. Un morceau supprimé de la bibliothèque disparaît de
/// l'historique (cascade).
@DriftAccessor(tables: [PlayHistory, Tracks, Artists, Albums])
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.attachedDatabase);

  List<Join<HasResultSet, dynamic>> get _trackJoins => [
    innerJoin(tracks, tracks.id.equalsExp(playHistory.trackId)),
    innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
    innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
  ];

  Track _readTrack(TypedResult row) => LibraryMappers.track(
    row.readTable(tracks),
    row.readTable(artists),
    row.readTable(albums),
  );

  // ---------------------------------------------------------------- Écriture

  Future<int> insert(ListenRecord listen) => into(playHistory).insert(
    PlayHistoryCompanion.insert(
      trackId: listen.trackId,
      playedAt: listen.playedAt,
      listenedMs: listen.listened.inMilliseconds,
      completed: listen.completed,
    ),
  );

  Future<void> updateListen(
    int entryId, {
    required Duration listened,
    required bool completed,
  }) async {
    await (update(playHistory)..where((row) => row.id.equals(entryId))).write(
      PlayHistoryCompanion(
        listenedMs: Value(listened.inMilliseconds),
        completed: Value(completed),
      ),
    );
  }

  Future<void> deleteEntry(int entryId) async {
    await (delete(playHistory)..where((row) => row.id.equals(entryId))).go();
  }

  /// Réinsère [entry] avec son identifiant ; sans effet si le morceau a
  /// disparu entre-temps.
  Future<void> restore(PlayHistoryEntry entry) => into(playHistory).insert(
    PlayHistoryCompanion.insert(
      id: Value(entry.id),
      trackId: entry.track.id,
      playedAt: entry.playedAt,
      listenedMs: entry.listened.inMilliseconds,
      completed: entry.completed,
    ),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> clear() async {
    await delete(playHistory).go();
  }

  // ---------------------------------------------------------------- Lecture

  Stream<List<PlayHistoryEntry>> watchHistory(int limit) =>
      (select(playHistory).join(_trackJoins)
            ..orderBy([
              OrderingTerm.desc(playHistory.playedAt),
              OrderingTerm.desc(playHistory.id),
            ])
            ..limit(limit))
          .map((row) {
            final entry = row.readTable(playHistory);
            return PlayHistoryEntry(
              id: entry.id,
              track: _readTrack(row),
              playedAt: entry.playedAt,
              listened: Duration(milliseconds: entry.listenedMs),
              completed: entry.completed,
            );
          })
          .watch();

  Stream<List<Track>> watchRecentlyPlayed(int limit) {
    final lastPlayed = playHistory.playedAt.max();
    return (select(playHistory).join(_trackJoins)
          ..addColumns([lastPlayed])
          ..where(tracks.isHidden.equals(false))
          ..groupBy([tracks.id])
          ..orderBy([
            OrderingTerm.desc(lastPlayed),
            OrderingTerm.asc(tracks.id),
          ])
          ..limit(limit))
        .map(_readTrack)
        .watch();
  }

  Stream<List<PlayCount>> watchMostPlayed(int limit) {
    final count = playHistory.id.count();
    final lastPlayed = playHistory.playedAt.max();
    return (select(playHistory).join(_trackJoins)
          ..addColumns([count, lastPlayed])
          ..where(tracks.isHidden.equals(false))
          ..groupBy([tracks.id])
          ..orderBy([
            OrderingTerm.desc(count),
            OrderingTerm.desc(lastPlayed),
            OrderingTerm.asc(tracks.id),
          ])
          ..limit(limit))
        .map(
          (row) => PlayCount(
            track: _readTrack(row),
            count: row.read(count)!,
            lastPlayedAt: row.read(lastPlayed)!,
          ),
        )
        .watch();
  }
}
