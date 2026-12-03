import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/listening_stats.dart';

void main() {
  final now = DateTime(2026, 12, 3, 10); // jeudi

  StatsRange range(StatsPeriod period, {int offset = 0, DateTime? first}) =>
      StatsWindow.of(period, now, offset: offset, firstListen: first).range;

  test('jour, avec décalage et changement d’année', () {
    expect(
      range(StatsPeriod.day),
      StatsRange(DateTime(2026, 12, 3), DateTime(2026, 12, 4)),
    );
    expect(
      range(StatsPeriod.day, offset: -3),
      StatsRange(DateTime(2026, 11, 30), DateTime(2026, 12)),
    );
    final newYear = StatsWindow.of(StatsPeriod.day, DateTime(2027));
    expect(newYear.range.start, DateTime(2027));
    expect(newYear.granularity, StatsGranularity.hour);
    expect(newYear.bucketStarts, hasLength(24));
  });

  test('semaine du lundi au lundi suivant', () {
    expect(
      range(StatsPeriod.week),
      StatsRange(DateTime(2026, 11, 30), DateTime(2026, 12, 7)),
    );
    expect(
      range(StatsPeriod.week, offset: -1),
      StatsRange(DateTime(2026, 11, 23), DateTime(2026, 11, 30)),
    );
    // Un lundi et un dimanche appartiennent à la même semaine.
    expect(
      StatsWindow.of(StatsPeriod.week, DateTime(2026, 12, 6, 23)).range,
      StatsWindow.of(StatsPeriod.week, DateTime(2026, 11, 30)).range,
    );
    final week = StatsWindow.of(StatsPeriod.week, now);
    expect(week.granularity, StatsGranularity.day);
    expect(week.bucketStarts.last, DateTime(2026, 12, 6));
  });

  test('mois et année, décalages à travers les années', () {
    expect(
      range(StatsPeriod.month, offset: -12),
      StatsRange(DateTime(2025, 12), DateTime(2026)),
    );
    expect(StatsWindow.of(StatsPeriod.month, now).bucketStarts, hasLength(31));
    expect(
      StatsWindow.of(StatsPeriod.month, DateTime(2028, 2, 10)).bucketStarts,
      hasLength(29),
    );
    expect(
      range(StatsPeriod.year, offset: -1),
      StatsRange(DateTime(2025), DateTime(2026)),
    );
    final year = StatsWindow.of(StatsPeriod.year, now);
    expect(year.granularity, StatsGranularity.month);
    expect(year.bucketStarts, hasLength(12));
  });

  test('depuis le début : par mois, puis par année au-delà de deux ans', () {
    final recent = StatsWindow.of(
      StatsPeriod.all,
      now,
      firstListen: DateTime(2025, 1, 20),
    );
    expect(recent.granularity, StatsGranularity.month);
    expect(recent.range, StatsRange(DateTime(2025), DateTime(2027)));
    expect(recent.bucketStarts, hasLength(24));

    final old = StatsWindow.of(
      StatsPeriod.all,
      now,
      firstListen: DateTime(2024, 12, 31),
    );
    expect(old.granularity, StatsGranularity.year);
    expect(old.bucketStarts, [DateTime(2024), DateTime(2025), DateTime(2026)]);

    final none = StatsWindow.of(StatsPeriod.all, now);
    expect(none.bucketStarts, [DateTime(2026, 12)]);
  });

  test('résumé : une barre par intervalle, zéro si aucune écoute', () {
    final window = StatsWindow.of(StatsPeriod.week, now);
    final summary = ListeningSummary.fromBuckets(
      window,
      listened: const Duration(minutes: 5),
      plays: 2,
      listenedByBucket: {DateTime(2026, 12, 2): const Duration(minutes: 5)},
    );
    expect(summary.isEmpty, isFalse);
    expect(summary.buckets, hasLength(7));
    expect(summary.buckets[2].listened, const Duration(minutes: 5));
    expect(summary.buckets[0].listened, Duration.zero);
    expect(window, StatsWindow.of(StatsPeriod.week, now));
    expect(window.hashCode, StatsWindow.of(StatsPeriod.week, now).hashCode);
  });
}
