import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/stats_dao.dart';
import 'package:melodix/data/repositories/history_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/stats_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

/// Jeu de données fixe : résultats attendus calculés à la main.
void main() {
  late AppDatabase db;
  late HistoryRepositoryImpl history;
  late StatsRepositoryImpl stats;
  late Map<String, Track> tracks;
  final now = DateTime(2026, 12, 3, 10); // jeudi

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final library = LibraryRepositoryImpl(db.libraryDao);
    history = HistoryRepositoryImpl(db.historyDao);
    stats = StatsRepositoryImpl(db.statsDao);
    await library.saveTracks([
      buildMetadata(
        '/m/a.mp3',
        title: 'Alpha',
        artist: 'Daft Punk',
        album: 'Discovery',
      ),
      buildMetadata(
        '/m/b.mp3',
        title: 'Beta',
        artist: 'Daft Punk',
        album: 'Discovery',
      ),
      buildMetadata(
        '/m/c.mp3',
        title: 'Gamma',
        artist: 'Joe Dassin',
        album: 'Été',
      ),
    ]);
    tracks = {
      for (final track
          in await library
              .watchTracks(const LibrarySort(TrackSortField.title))
              .first)
        track.title: track,
    };
    Future<void> listen(String title, DateTime at, int minutes) =>
        history.record(
          ListenRecord(
            trackId: tracks[title]!.id,
            playedAt: at,
            listened: Duration(minutes: minutes),
          ),
        );
    await listen('Alpha', DateTime(2026, 12, 1, 9, 10), 3);
    await listen('Alpha', DateTime(2026, 12, 1, 9, 40), 1);
    await listen('Beta', DateTime(2026, 12, 1, 21), 4);
    await listen('Gamma', DateTime(2026, 12, 2, 8), 10);
    await listen('Alpha', DateTime(2026, 11, 30, 23, 30), 2);
    await listen('Gamma', DateTime(2026, 11, 29, 12), 5);
    await listen('Beta', DateTime(2025, 6, 15, 10), 6);
  });
  tearDown(() => db.close());

  Future<ListeningSummary> summary(
    StatsPeriod period, {
    int offset = 0,
  }) async => stats
      .watchSummary(
        StatsWindow.of(
          period,
          now,
          offset: offset,
          firstListen: await stats.watchFirstListen().first,
        ),
      )
      .first;

  Map<DateTime, int> nonEmptyMinutes(ListeningSummary summary) => {
    for (final bucket in summary.buckets)
      if (bucket.listened > Duration.zero)
        bucket.start: bucket.listened.inMinutes,
  };

  test('première écoute', () async {
    expect(await stats.watchFirstListen().first, DateTime(2025, 6, 15, 10));
  });

  test('jour : totaux et répartition par heure', () async {
    final day = await summary(StatsPeriod.day, offset: -2);
    expect(day.plays, 3);
    expect(day.listened, const Duration(minutes: 8));
    expect(day.buckets, hasLength(24));
    expect(nonEmptyMinutes(day), {
      DateTime(2026, 12, 1, 9): 4,
      DateTime(2026, 12, 1, 21): 4,
    });

    expect((await summary(StatsPeriod.day)).isEmpty, isTrue);
  });

  test('semaine du lundi au dimanche, semaine précédente', () async {
    final week = await summary(StatsPeriod.week);
    expect(week.plays, 5);
    expect(week.listened, const Duration(minutes: 20));
    expect(week.buckets, hasLength(7));
    expect(week.buckets.first.start, DateTime(2026, 11, 30));
    expect(nonEmptyMinutes(week), {
      DateTime(2026, 11, 30): 2,
      DateTime(2026, 12): 8,
      DateTime(2026, 12, 2): 10,
    });

    final previous = await summary(StatsPeriod.week, offset: -1);
    expect(previous.plays, 1);
    expect(previous.listened, const Duration(minutes: 5));
  });

  test('mois et année', () async {
    final month = await summary(StatsPeriod.month);
    expect(month.plays, 4);
    expect(month.listened, const Duration(minutes: 18));
    expect(month.buckets, hasLength(31));
    expect(
      (await summary(StatsPeriod.month, offset: -1)).listened,
      const Duration(minutes: 7),
    );

    final year = await summary(StatsPeriod.year);
    expect(year.plays, 6);
    expect(year.buckets, hasLength(12));
    expect(nonEmptyMinutes(year), {
      DateTime(2026, 11): 7,
      DateTime(2026, 12): 18,
    });
  });

  test('depuis le début : par mois depuis la première écoute', () async {
    final all = await summary(StatsPeriod.all);
    expect(all.plays, 7);
    expect(all.listened, const Duration(minutes: 31));
    expect(all.buckets, hasLength(19));
    expect(all.buckets.first.start, DateTime(2025, 6));
    expect(nonEmptyMinutes(all), {
      DateTime(2025, 6): 6,
      DateTime(2026, 11): 7,
      DateTime(2026, 12): 18,
    });
  });

  test('depuis le début sur plus de deux ans : par année', () async {
    await history.record(
      ListenRecord(
        trackId: tracks['Alpha']!.id,
        playedAt: DateTime(2023, 2),
        listened: const Duration(minutes: 1),
      ),
    );
    final all = await summary(StatsPeriod.all);
    expect(all.buckets.map((bucket) => bucket.start), [
      DateTime(2023),
      DateTime(2024),
      DateTime(2025),
      DateTime(2026),
    ]);
    expect(nonEmptyMinutes(all), {
      DateTime(2023): 1,
      DateTime(2025): 6,
      DateTime(2026): 25,
    });
  });

  group('classements de la semaine', () {
    final week = StatsWindow.of(StatsPeriod.week, now).range;

    Future<List<(String, int, int)>> top(
      TopCategory category,
      TopMetric metric,
    ) async => [
      for (final item
          in await stats.watchTop(category, week, metric: metric).first)
        (item.title, item.plays, item.listened.inMinutes),
    ];

    test('morceaux par écoutes puis par durée', () async {
      expect(await top(TopCategory.tracks, TopMetric.plays), [
        ('Alpha', 3, 6),
        ('Gamma', 1, 10),
        ('Beta', 1, 4),
      ]);
      expect(await top(TopCategory.tracks, TopMetric.duration), [
        ('Gamma', 1, 10),
        ('Alpha', 3, 6),
        ('Beta', 1, 4),
      ]);
      final [first, ...] = await stats.watchTop(TopCategory.tracks, week).first;
      expect(first.track, tracks['Alpha']);
      expect(first.subtitle, 'Daft Punk');
    });

    test('artistes et albums', () async {
      expect(await top(TopCategory.artists, TopMetric.plays), [
        ('Daft Punk', 4, 10),
        ('Joe Dassin', 1, 10),
      ]);
      expect(await top(TopCategory.albums, TopMetric.duration), [
        ('Discovery', 4, 10),
        ('Été', 1, 10),
      ]);
      final [album, ...] = await stats.watchTop(TopCategory.albums, week).first;
      expect(album.subtitle, 'Daft Punk');
    });

    test('limite et période sans écoute', () async {
      expect(
        await stats.watchTop(TopCategory.tracks, week, limit: 1).first,
        hasLength(1),
      );
      final empty = StatsWindow.of(StatsPeriod.week, now, offset: -10).range;
      expect(await stats.watchTop(TopCategory.artists, empty).first, isEmpty);
    });
  });

  test('mise à jour après une nouvelle écoute', () async {
    final window = StatsWindow.of(StatsPeriod.day, now);
    final emitted = expectLater(
      stats.watchSummary(window).map((summary) => summary.plays),
      emitsInOrder([0, 1]),
    );
    await pumpEventQueue();
    await history.record(
      ListenRecord(
        trackId: tracks['Beta']!.id,
        playedAt: DateTime(2026, 12, 3, 9, 30),
        listened: const Duration(minutes: 2),
      ),
    );
    await emitted;
  });

  test('un morceau supprimé sort des statistiques', () async {
    await LibraryRepositoryImpl(db.libraryDao).deleteTracks(['/m/c.mp3']);
    final week = await summary(StatsPeriod.week);
    expect(week.plays, 4);
    expect(week.listened, const Duration(minutes: 10));
  });

  test('erreur de base : DatabaseFailure', () async {
    final dao = _MockStatsDao();
    when(dao.watchFirstListen).thenAnswer(
      (_) => Stream.error(
        SqliteException(extendedResultCode: 11, message: 'corrupt'),
      ),
    );
    await expectLater(
      StatsRepositoryImpl(dao).watchFirstListen(),
      emitsError(isA<DatabaseFailure>()),
    );
  });
}

class _MockStatsDao extends Mock implements StatsDao {}
