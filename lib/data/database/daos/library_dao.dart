import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/duplicate_group.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/services/duplicate_key.dart';
import 'package:melodix/domain/services/text_normalizer.dart';

part 'library_dao.g.dart';

/// Requêtes de la bibliothèque (morceaux, albums, artistes).
///
/// Uniquement des API typées de drift : toutes les valeurs sont passées en
/// paramètres liés.
@DriftAccessor(tables: [Artists, Albums, Tracks])
class LibraryDao extends DatabaseAccessor<AppDatabase> with _$LibraryDaoMixin {
  LibraryDao(super.attachedDatabase);

  /// Nombre maximal de valeurs par clause `IN`.
  static const int _chunkSize = 500;

  // ---------------------------------------------------------------- Morceaux

  JoinedSelectStatement<HasResultSet, dynamic> _trackQuery() =>
      select(tracks).join([
        innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
        innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
      ])..where(tracks.isHidden.equals(false));

  Track _readTrack(TypedResult row) => LibraryMappers.track(
    row.readTable(tracks),
    row.readTable(artists),
    row.readTable(albums),
  );

  Expression<String> get _albumTitleKey => albums.title.collate(Collate.noCase);

  List<OrderingTerm> get _discAndTrackOrder => [
    OrderingTerm.asc(tracks.discNumber, nulls: NullsOrder.last),
    OrderingTerm.asc(tracks.trackNumber, nulls: NullsOrder.last),
  ];

  List<OrderingTerm> _trackOrdering(LibrarySort<TrackSortField> sort) {
    final mode = sort.ascending ? OrderingMode.asc : OrderingMode.desc;
    final primary = switch (sort.field) {
      TrackSortField.title => [
        OrderingTerm(expression: tracks.titleNormalized, mode: mode),
      ],
      TrackSortField.artist => [
        OrderingTerm(expression: artists.nameNormalized, mode: mode),
        OrderingTerm.asc(_albumTitleKey),
        ..._discAndTrackOrder,
      ],
      TrackSortField.album => [
        OrderingTerm(expression: _albumTitleKey, mode: mode),
        ..._discAndTrackOrder,
      ],
      TrackSortField.dateAdded => [
        OrderingTerm(expression: tracks.dateAdded, mode: mode),
      ],
      TrackSortField.duration => [
        OrderingTerm(expression: tracks.durationMs, mode: mode),
      ],
    };
    return [
      ...primary,
      OrderingTerm.asc(tracks.titleNormalized),
      OrderingTerm.asc(tracks.id),
    ];
  }

  Stream<List<Track>> watchTracks(LibrarySort<TrackSortField> sort) =>
      (_trackQuery()..orderBy(_trackOrdering(sort))).map(_readTrack).watch();

  Stream<List<Track>> watchAlbumTracks(int albumId) =>
      (_trackQuery()
            ..where(tracks.albumId.equals(albumId))
            ..orderBy([
              ..._discAndTrackOrder,
              OrderingTerm.asc(tracks.titleNormalized),
            ]))
          .map(_readTrack)
          .watch();

  Stream<List<Track>> watchArtistTracks(int artistId) =>
      (_trackQuery()
            ..where(tracks.artistId.equals(artistId))
            ..orderBy([
              OrderingTerm.asc(tracks.titleNormalized),
              OrderingTerm.asc(tracks.id),
            ]))
          .map(_readTrack)
          .watch();

  // ------------------------------------------------------------------ Albums

  ({
    JoinedSelectStatement<HasResultSet, dynamic> query,
    Album Function(TypedResult) read,
  })
  _albumSelect() {
    final trackCount = tracks.id.count();
    final totalDuration = tracks.durationMs.sum();
    final query =
        select(albums).join([
            innerJoin(artists, artists.id.equalsExp(albums.artistId)),
            innerJoin(
              tracks,
              tracks.albumId.equalsExp(albums.id),
              useColumns: false,
            ),
          ])
          ..addColumns([trackCount, totalDuration])
          ..where(tracks.isHidden.equals(false))
          ..groupBy([albums.id]);
    return (
      query: query,
      read: (row) => LibraryMappers.album(
        row.readTable(albums),
        row.readTable(artists),
        trackCount: row.read(trackCount) ?? 0,
        totalDurationMs: row.read(totalDuration) ?? 0,
      ),
    );
  }

  Stream<List<Album>> watchAlbums(LibrarySort<AlbumSortField> sort) {
    final (:query, :read) = _albumSelect();
    final mode = sort.ascending ? OrderingMode.asc : OrderingMode.desc;
    query.orderBy([
      ...switch (sort.field) {
        AlbumSortField.title => [
          OrderingTerm(expression: _albumTitleKey, mode: mode),
        ],
        AlbumSortField.artist => [
          OrderingTerm(expression: artists.nameNormalized, mode: mode),
          OrderingTerm.desc(albums.year, nulls: NullsOrder.last),
        ],
        AlbumSortField.year => [
          OrderingTerm(
            expression: albums.year,
            mode: mode,
            nulls: NullsOrder.last,
          ),
        ],
      },
      OrderingTerm.asc(_albumTitleKey),
      OrderingTerm.asc(albums.id),
    ]);
    return query.map(read).watch();
  }

  Stream<Album?> watchAlbum(int albumId) {
    final (:query, :read) = _albumSelect();
    query.where(albums.id.equals(albumId));
    return query.map(read).watchSingleOrNull();
  }

  Stream<List<Album>> watchArtistAlbums(int artistId) {
    final (:query, :read) = _albumSelect();
    query
      ..where(
        albums.id.isInQuery(
          selectOnly(tracks)
            ..addColumns([tracks.albumId])
            ..where(
              tracks.artistId.equals(artistId) & tracks.isHidden.equals(false),
            ),
        ),
      )
      ..orderBy([
        OrderingTerm.desc(albums.year, nulls: NullsOrder.last),
        OrderingTerm.asc(_albumTitleKey),
      ]);
    return query.map(read).watch();
  }

  // ---------------------------------------------------------------- Artistes

  ({
    JoinedSelectStatement<HasResultSet, dynamic> query,
    Artist Function(TypedResult) read,
    Expression<int> trackCount,
  })
  _artistSelect() {
    final trackCount = tracks.id.count();
    final albumCount = tracks.albumId.count(distinct: true);
    final artwork = albums.artworkPath.max();
    final query =
        select(artists).join([
            innerJoin(
              tracks,
              tracks.artistId.equalsExp(artists.id),
              useColumns: false,
            ),
            innerJoin(
              albums,
              albums.id.equalsExp(tracks.albumId),
              useColumns: false,
            ),
          ])
          ..addColumns([trackCount, albumCount, artwork])
          ..where(tracks.isHidden.equals(false))
          ..groupBy([artists.id]);
    return (
      query: query,
      trackCount: trackCount,
      read: (row) => LibraryMappers.artist(
        row.readTable(artists),
        albumCount: row.read(albumCount) ?? 0,
        trackCount: row.read(trackCount) ?? 0,
        artworkPath: row.read(artwork),
      ),
    );
  }

  Stream<List<Artist>> watchArtists(LibrarySort<ArtistSortField> sort) {
    final (:query, :read, :trackCount) = _artistSelect();
    final mode = sort.ascending ? OrderingMode.asc : OrderingMode.desc;
    query.orderBy([
      switch (sort.field) {
        ArtistSortField.name => OrderingTerm(
          expression: artists.nameNormalized,
          mode: mode,
        ),
        ArtistSortField.trackCount => OrderingTerm(
          expression: trackCount,
          mode: mode,
        ),
      },
      OrderingTerm.asc(artists.nameNormalized),
      OrderingTerm.asc(artists.id),
    ]);
    return query.map(read).watch();
  }

  Stream<Artist?> watchArtist(int artistId) {
    final (:query, :read, trackCount: _) = _artistSelect();
    query.where(artists.id.equals(artistId));
    return query.map(read).watchSingleOrNull();
  }

  // ------------------------------------------------------------------ Bilans

  Stream<LibrarySummary> watchSummary() {
    final trackCount = tracks.id.count();
    final unavailable = tracks.id.count(
      filter: tracks.isAvailable.equals(false),
    );
    final query = selectOnly(tracks)
      ..addColumns([trackCount, unavailable])
      ..where(tracks.isHidden.equals(false));
    return query
        .map(
          (row) => LibrarySummary(
            trackCount: row.read(trackCount) ?? 0,
            unavailableCount: row.read(unavailable) ?? 0,
          ),
        )
        .watchSingle();
  }

  /// Durée arrondie à la seconde, clé des doublons logiques.
  Expression<int> get _durationSeconds =>
      (tracks.durationMs + const Constant(500)) / const Constant(1000);

  Stream<List<DuplicateGroup>> watchDuplicates() {
    final keys = selectOnly(tracks)
      ..addColumns([tracks.titleNormalized])
      ..where(tracks.isHidden.equals(false))
      ..groupBy([
        tracks.titleNormalized,
        tracks.artistId,
        _durationSeconds,
      ], having: tracks.id.count().isBiggerThanValue(1));
    return keys
        .map((row) => row.read(tracks.titleNormalized)!)
        .watch()
        .asyncMap(_duplicateGroups);
  }

  Future<List<DuplicateGroup>> _duplicateGroups(List<String> titles) async {
    if (titles.isEmpty) {
      return const [];
    }
    final groups = <(String, int, int), List<Track>>{};
    for (final chunk in _chunks(titles.toSet().toList())) {
      final rows =
          await (_trackQuery()
                ..where(tracks.titleNormalized.isIn(chunk))
                ..orderBy([
                  OrderingTerm.asc(tracks.titleNormalized),
                  OrderingTerm.asc(tracks.filePath),
                ]))
              .get();
      for (final row in rows) {
        final track = row.readTable(tracks);
        final key = (
          track.titleNormalized,
          track.artistId,
          (track.durationMs + 500) ~/ 1000,
        );
        (groups[key] ??= []).add(_readTrack(row));
      }
    }
    return [
      for (final tracks in groups.values)
        if (tracks.length > 1) DuplicateGroup(tracks),
    ];
  }

  // -------------------------------------------------------------- Écritures

  Future<Map<String, IndexedFile>> indexedFiles() async {
    final query = selectOnly(tracks)
      ..addColumns([
        tracks.filePath,
        tracks.fileSize,
        tracks.dateModified,
        tracks.isAvailable,
      ]);
    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(tracks.filePath)!: IndexedFile(
          stamp: AudioFileStamp(
            path: row.read(tracks.filePath)!,
            size: row.read(tracks.fileSize)!,
            modified: row.read(tracks.dateModified)!,
          ),
          isAvailable: row.read(tracks.isAvailable)!,
        ),
    };
  }

  Future<Map<String, List<String>>> logicalKeys() async {
    final query =
        selectOnly(tracks).join([
            innerJoin(
              artists,
              artists.id.equalsExp(tracks.artistId),
              useColumns: false,
            ),
          ])
          ..addColumns([
            tracks.titleNormalized,
            artists.nameNormalized,
            tracks.durationMs,
            tracks.filePath,
          ])
          ..where(tracks.isHidden.equals(false));
    final groups = <String, List<String>>{};
    for (final row in await query.get()) {
      final key = logicalTrackKey(
        title: row.read(tracks.titleNormalized)!,
        artist: row.read(artists.nameNormalized)!,
        duration: Duration(milliseconds: row.read(tracks.durationMs)!),
      );
      (groups[key] ??= []).add(row.read(tracks.filePath)!);
    }
    return groups;
  }

  /// Crée ou met à jour les morceaux (clé : chemin) dans une transaction.
  Future<void> saveTracks(List<TrackMetadata> items, {required DateTime now}) {
    if (items.isEmpty) {
      return Future.value();
    }
    return transaction(() async {
      final artistIds = <String, int>{};
      final albumRows = <(String, int), AlbumRow>{};
      for (final item in items) {
        final artistId = await _artistId(item.artistName, artistIds);
        final albumArtistId = await _artistId(item.albumArtistName, artistIds);
        final albumId = await _albumId(item, albumArtistId, albumRows);
        final values = TracksCompanion(
          title: Value(item.title),
          titleNormalized: Value(normalizeText(item.title)),
          artistId: Value(artistId),
          albumId: Value(albumId),
          durationMs: Value(item.duration.inMilliseconds),
          trackNumber: Value(item.trackNumber),
          discNumber: Value(item.discNumber),
          year: Value(item.year),
          genre: Value(item.genre),
          bitrate: Value(item.bitrateKbps),
          format: Value(item.format),
          fileSize: Value(item.fileSize),
          dateModified: Value(item.dateModified),
          isAvailable: const Value(true),
        );
        await into(tracks).insert(
          values.copyWith(
            filePath: Value(item.filePath),
            dateAdded: Value(now),
          ),
          onConflict: DoUpdate((_) => values, target: [tracks.filePath]),
        );
      }
      await _deleteOrphans();
    });
  }

  Future<int> _artistId(String name, Map<String, int> cache) async {
    final cached = cache[name];
    if (cached != null) {
      return cached;
    }
    final existing = await (select(
      artists,
    )..where((row) => row.name.equals(name))).getSingleOrNull();
    final id =
        existing?.id ??
        await into(artists).insert(
          ArtistsCompanion.insert(
            name: name,
            nameNormalized: normalizeText(name),
          ),
        );
    return cache[name] = id;
  }

  Future<int> _albumId(
    TrackMetadata item,
    int artistId,
    Map<(String, int), AlbumRow> cache,
  ) async {
    final key = (item.albumTitle, artistId);
    var album =
        cache[key] ??
        await (select(albums)..where(
              (row) =>
                  row.title.equals(item.albumTitle) &
                  row.artistId.equals(artistId),
            ))
            .getSingleOrNull();
    if (album == null) {
      final id = await into(albums).insert(
        AlbumsCompanion.insert(
          title: item.albumTitle,
          artistId: artistId,
          year: Value(item.year),
          artworkPath: Value(item.artworkPath),
        ),
      );
      album = AlbumRow(
        id: id,
        title: item.albumTitle,
        artistId: artistId,
        year: item.year,
        artworkPath: item.artworkPath,
      );
    } else if ((album.artworkPath == null && item.artworkPath != null) ||
        (album.year == null && item.year != null)) {
      album = album.copyWith(
        artworkPath: Value(album.artworkPath ?? item.artworkPath),
        year: Value(album.year ?? item.year),
      );
      await update(albums).replace(album);
    }
    cache[key] = album;
    return album.id;
  }

  Future<void> markUnavailable(Iterable<String> filePaths) async {
    for (final chunk in _chunks(filePaths.toList())) {
      await (update(tracks)..where((row) => row.filePath.isIn(chunk))).write(
        const TracksCompanion(isAvailable: Value(false)),
      );
    }
  }

  Future<int> deleteTracks(Iterable<String> filePaths) {
    final paths = filePaths.toList();
    if (paths.isEmpty) {
      return Future.value(0);
    }
    return transaction(() async {
      var deleted = 0;
      for (final chunk in _chunks(paths)) {
        deleted += await (delete(
          tracks,
        )..where((row) => row.filePath.isIn(chunk))).go();
      }
      await _deleteOrphans();
      return deleted;
    });
  }

  /// Supprime les albums sans morceau, puis les artistes sans morceau ni
  /// album.
  Future<void> _deleteOrphans() async {
    await (delete(albums)..where(
          (album) => notExistsQuery(
            select(tracks)..where((track) => track.albumId.equalsExp(album.id)),
          ),
        ))
        .go();
    await (delete(artists)..where(
          (artist) =>
              notExistsQuery(
                select(tracks)
                  ..where((track) => track.artistId.equalsExp(artist.id)),
              ) &
              notExistsQuery(
                select(albums)
                  ..where((album) => album.artistId.equalsExp(artist.id)),
              ),
        ))
        .go();
  }

  Future<Set<String>> artworkPaths() async {
    final query = selectOnly(albums)
      ..addColumns([albums.artworkPath])
      ..where(albums.artworkPath.isNotNull());
    final rows = await query.map((row) => row.read(albums.artworkPath)!).get();
    return rows.toSet();
  }

  Future<void> clearArtwork(Iterable<String> artworkPaths) async {
    for (final chunk in _chunks(artworkPaths.toList())) {
      await (update(albums)..where((row) => row.artworkPath.isIn(chunk))).write(
        const AlbumsCompanion(artworkPath: Value(null)),
      );
    }
  }

  static Iterable<List<String>> _chunks(List<String> values) sync* {
    for (var start = 0; start < values.length; start += _chunkSize) {
      yield values.sublist(
        start,
        start + _chunkSize < values.length ? start + _chunkSize : values.length,
      );
    }
  }
}
