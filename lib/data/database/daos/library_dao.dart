import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/favorites.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/services/duplicate_key.dart';
import 'package:melodix/domain/services/text_normalizer.dart';
import 'package:path/path.dart' as p;

part 'library_dao.g.dart';

/// Requêtes de la bibliothèque (morceaux, albums, artistes).
///
/// Uniquement des API typées de drift : toutes les valeurs sont passées en
/// paramètres liés.
@DriftAccessor(tables: [Artists, Albums, Tracks, Favorites])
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

  Stream<List<Track>> watchTracks(
    LibrarySort<TrackSortField> sort, {
    TrackFilter filter = TrackFilter.none,
  }) =>
      (_trackQuery()
            ..where(_filterCondition(filter))
            ..orderBy(_trackOrdering(sort)))
          .map(_readTrack)
          .watch();

  /// Condition SQL des filtres, construite uniquement avec des expressions
  /// typées (valeurs liées) ; les jokers de `LIKE` sont échappés.
  Expression<bool> _filterCondition(TrackFilter filter) {
    final conditions = <Expression<bool>>[
      if (filter.genres.isNotEmpty) tracks.genre.isIn(filter.genres),
      ...switch (filter.duration) {
        DurationRange.any => const <Expression<bool>>[],
        DurationRange.short => [
          tracks.durationMs.isSmallerThanValue(
            DurationRange.shortLimit.inMilliseconds,
          ),
        ],
        DurationRange.medium => [
          tracks.durationMs.isBetweenValues(
            DurationRange.shortLimit.inMilliseconds,
            DurationRange.longLimit.inMilliseconds,
          ),
        ],
        DurationRange.long => [
          tracks.durationMs.isBiggerThanValue(
            DurationRange.longLimit.inMilliseconds,
          ),
        ],
      },
      if (filter.folders.isNotEmpty)
        Expression.or([
          for (final folder in filter.folders)
            tracks.filePath.like(
              '${_escapeLike(folder)}/%',
              escapeChar: _likeEscape,
            ),
        ]),
      if (filter.favoritesOnly)
        tracks.id.isInQuery(
          selectOnly(favorites)..addColumns([favorites.trackId]),
        ),
    ];
    return conditions.isEmpty
        ? const Constant(true)
        : Expression.and(conditions);
  }

  /// Caractère d'échappement de `LIKE` (une barre oblique inverse).
  static const String _likeEscape = r'\';

  static String _escapeLike(String value) => value
      .replaceAll(_likeEscape, '$_likeEscape$_likeEscape')
      .replaceAll('%', '$_likeEscape%')
      .replaceAll('_', '${_likeEscape}_');

  /// Morceaux [ids] dans l'ordre donné (résultats de recherche), restreints
  /// par [filter].
  Future<List<Track>> tracksByIds(
    List<int> ids, {
    TrackFilter filter = TrackFilter.none,
  }) async {
    if (ids.isEmpty) {
      return const [];
    }
    final rows =
        await (_trackQuery()
              ..where(tracks.id.isIn(ids) & _filterCondition(filter)))
            .map(_readTrack)
            .get();
    final byId = {for (final track in rows) track.id: track};
    return [for (final id in ids) ?byId[id]];
  }

  /// Genres et dossiers des morceaux visibles, en une requête.
  Stream<FilterOptions> watchFilterOptions() {
    final query = selectOnly(tracks)
      ..addColumns([tracks.genre, tracks.filePath])
      ..where(tracks.isHidden.equals(false));
    return query.watch().map((rows) {
      final genres = <String>{};
      final folders = <String>{};
      for (final row in rows) {
        if (row.read(tracks.genre) case final genre? when genre.isNotEmpty) {
          genres.add(genre);
        }
        folders.add(p.posix.dirname(row.read(tracks.filePath)!));
      }
      return FilterOptions(
        genres: genres.toList()
          ..sort((a, b) => normalizeText(a).compareTo(normalizeText(b))),
        folders: folders.toList()..sort(),
      );
    });
  }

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

  /// Albums [ids] dans l'ordre donné.
  Future<List<Album>> albumsByIds(List<int> ids) async {
    if (ids.isEmpty) {
      return const [];
    }
    final (:query, :read) = _albumSelect();
    query.where(albums.id.isIn(ids));
    final byId = {
      for (final album in await query.map(read).get()) album.id: album,
    };
    return [for (final id in ids) ?byId[id]];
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

  /// Artistes [ids] dans l'ordre donné.
  Future<List<Artist>> artistsByIds(List<int> ids) async {
    if (ids.isEmpty) {
      return const [];
    }
    final (:query, :read, trackCount: _) = _artistSelect();
    query.where(artists.id.isIn(ids));
    final byId = {
      for (final artist in await query.map(read).get()) artist.id: artist,
    };
    return [for (final id in ids) ?byId[id]];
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

  Stream<List<Track>> watchHiddenTracks() =>
      (select(tracks).join([
              innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
              innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
            ])
            ..where(tracks.isHidden.equals(true))
            ..orderBy([
              OrderingTerm.asc(tracks.titleNormalized),
              OrderingTerm.asc(tracks.id),
            ]))
          .map(_readTrack)
          .watch();

  /// Masque ou réaffiche des morceaux, par paquets, en une transaction.
  Future<void> setHidden(Iterable<int> trackIds, {required bool hidden}) =>
      transaction(() async {
        for (final chunk in _chunks(trackIds.toSet().toList())) {
          await (update(tracks)..where((row) => row.id.isIn(chunk))).write(
            TracksCompanion(isHidden: Value(hidden)),
          );
        }
      });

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

  static Iterable<List<T>> _chunks<T>(List<T> values) sync* {
    for (var start = 0; start < values.length; start += _chunkSize) {
      yield values.sublist(
        start,
        start + _chunkSize < values.length ? start + _chunkSize : values.length,
      );
    }
  }
}
