import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/play_history.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/listening_stats.dart';

part 'stats_dao.g.dart';

/// Statistiques d'écoute : uniquement des requêtes agrégées (`SUM`,
/// `COUNT`, `MIN`, `GROUP BY`) en API typée de drift, toutes les valeurs
/// passées en paramètres liés. Les intervalles du graphique sont calculés
/// en heure locale par SQLite.
@DriftAccessor(tables: [PlayHistory, Tracks, Artists, Albums])
class StatsDao extends DatabaseAccessor<AppDatabase> with _$StatsDaoMixin {
  StatsDao(super.attachedDatabase);

  /// Format `strftime` de la clé d'intervalle, par découpage.
  static const Map<StatsGranularity, String> _bucketFormats = {
    StatsGranularity.hour: '%Y-%m-%d %H',
    StatsGranularity.day: '%Y-%m-%d',
    StatsGranularity.month: '%Y-%m',
    StatsGranularity.year: '%Y',
  };

  static final RegExp _digits = RegExp(r'\d+');

  Expression<bool> _within(StatsRange range) =>
      playHistory.playedAt.isBiggerOrEqualValue(range.start) &
      playHistory.playedAt.isSmallerThanValue(range.end);

  Stream<DateTime?> watchFirstListen() {
    final first = playHistory.playedAt.min();
    return (selectOnly(
      playHistory,
    )..addColumns([first])).map((row) => row.read(first)).watchSingle();
  }

  Stream<ListeningSummary> watchSummary(StatsWindow window) {
    final listened = playHistory.listenedMs.sum();
    final plays = playHistory.id.count();
    final totals = selectOnly(playHistory)
      ..addColumns([listened, plays])
      ..where(_within(window.range));
    return totals.watchSingle().asyncMap(
      (row) async => ListeningSummary.fromBuckets(
        window,
        listened: Duration(milliseconds: row.read(listened) ?? 0),
        plays: row.read(plays) ?? 0,
        listenedByBucket: await _listenedByBucket(window),
      ),
    );
  }

  Future<Map<DateTime, Duration>> _listenedByBucket(StatsWindow window) async {
    final key = playHistory.playedAt
        .modify(const DateTimeModifier.localTime())
        .strftime(_bucketFormats[window.granularity]!);
    final listened = playHistory.listenedMs.sum();
    final rows =
        await (selectOnly(playHistory)
              ..addColumns([key, listened])
              ..where(_within(window.range))
              ..groupBy([key]))
            .get();
    return {
      for (final row in rows)
        _parseBucket(row.read(key)!): Duration(
          milliseconds: row.read(listened) ?? 0,
        ),
    };
  }

  /// `2026-12-03 09` → 3 décembre 2026 à 9 h (heure locale).
  static DateTime _parseBucket(String key) {
    final parts = [
      for (final match in _digits.allMatches(key)) int.parse(match[0]!),
    ];
    return DateTime(
      parts[0],
      parts.length > 1 ? parts[1] : 1,
      parts.length > 2 ? parts[2] : 1,
      parts.length > 3 ? parts[3] : 0,
    );
  }

  Stream<List<TopItem>> watchTop(
    TopCategory category,
    StatsRange range, {
    required TopMetric metric,
    required int limit,
  }) {
    final plays = playHistory.id.count();
    final listened = playHistory.listenedMs.sum();
    final byMetric = switch (metric) {
      TopMetric.plays => [
        OrderingTerm.desc(plays),
        OrderingTerm.desc(listened),
      ],
      TopMetric.duration => [
        OrderingTerm.desc(listened),
        OrderingTerm.desc(plays),
      ],
    };
    final artistOf = switch (category) {
      TopCategory.albums => albums.artistId,
      TopCategory.tracks || TopCategory.artists => tracks.artistId,
    };
    final query =
        select(playHistory).join([
            innerJoin(tracks, tracks.id.equalsExp(playHistory.trackId)),
            innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
            innerJoin(artists, artists.id.equalsExp(artistOf)),
          ])
          ..addColumns([plays, listened])
          ..where(_within(range))
          ..limit(limit);
    switch (category) {
      case TopCategory.tracks:
        query
          ..groupBy([tracks.id])
          ..orderBy([
            ...byMetric,
            OrderingTerm.asc(tracks.titleNormalized),
            OrderingTerm.asc(tracks.id),
          ]);
      case TopCategory.artists:
        query
          ..groupBy([artists.id])
          ..orderBy([
            ...byMetric,
            OrderingTerm.asc(artists.nameNormalized),
            OrderingTerm.asc(artists.id),
          ]);
      case TopCategory.albums:
        query
          ..groupBy([albums.id])
          ..orderBy([
            ...byMetric,
            OrderingTerm.asc(albums.title),
            OrderingTerm.asc(albums.id),
          ]);
    }
    return query.map((row) {
      final count = row.read(plays)!;
      final time = Duration(milliseconds: row.read(listened) ?? 0);
      final artist = row.readTable(artists);
      final album = row.readTable(albums);
      switch (category) {
        case TopCategory.tracks:
          final track = LibraryMappers.track(
            row.readTable(tracks),
            artist,
            album,
          );
          return TopItem(
            id: track.id,
            title: track.title,
            subtitle: track.artistName,
            artworkPath: track.artworkPath,
            plays: count,
            listened: time,
            track: track,
          );
        case TopCategory.artists:
          return TopItem(
            id: artist.id,
            title: artist.name,
            plays: count,
            listened: time,
          );
        case TopCategory.albums:
          return TopItem(
            id: album.id,
            title: album.title,
            subtitle: artist.name,
            artworkPath: album.artworkPath,
            plays: count,
            listened: time,
          );
      }
    }).watch();
  }
}
