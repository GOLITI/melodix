import 'package:melodix/domain/entities/track.dart';

/// Période affichée par l'écran Statistiques.
enum StatsPeriod { day, week, month, year, all }

/// Découpage du graphique du temps d'écoute.
enum StatsGranularity { hour, day, month, year }

/// Plage de dates locale [start, end).
final class StatsRange {
  const StatsRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is StatsRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Période calendaire et découpage de son graphique.
final class StatsWindow {
  const StatsWindow(this.range, this.granularity);

  /// Fenêtre de [period] contenant [now], décalée de [offset] périodes
  /// (-1 : la précédente). La semaine commence le lundi.
  ///
  /// Pour [StatsPeriod.all], la fenêtre part de [firstListen] (aujourd'hui
  /// s'il n'y a aucune écoute) : par mois, ou par année au-delà de deux ans.
  factory StatsWindow.of(
    StatsPeriod period,
    DateTime now, {
    int offset = 0,
    DateTime? firstListen,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    switch (period) {
      case StatsPeriod.day:
        final day = DateTime(today.year, today.month, today.day + offset);
        return StatsWindow(
          StatsRange(day, DateTime(day.year, day.month, day.day + 1)),
          StatsGranularity.hour,
        );
      case StatsPeriod.week:
        final monday = DateTime(
          today.year,
          today.month,
          today.day - (today.weekday - DateTime.monday) + 7 * offset,
        );
        return StatsWindow(
          StatsRange(
            monday,
            DateTime(monday.year, monday.month, monday.day + 7),
          ),
          StatsGranularity.day,
        );
      case StatsPeriod.month:
        return StatsWindow(
          StatsRange(
            DateTime(today.year, today.month + offset),
            DateTime(today.year, today.month + offset + 1),
          ),
          StatsGranularity.day,
        );
      case StatsPeriod.year:
        return StatsWindow(
          StatsRange(
            DateTime(today.year + offset),
            DateTime(today.year + offset + 1),
          ),
          StatsGranularity.month,
        );
      case StatsPeriod.all:
        final first = (firstListen ?? now).toLocal();
        final months =
            (today.year - first.year) * 12 + today.month - first.month + 1;
        if (months > maxMonthlyBars) {
          return StatsWindow(
            StatsRange(DateTime(first.year), DateTime(today.year + 1)),
            StatsGranularity.year,
          );
        }
        return StatsWindow(
          StatsRange(
            DateTime(first.year, first.month),
            DateTime(today.year, today.month + 1),
          ),
          StatsGranularity.month,
        );
    }
  }

  /// Nombre de mois au-delà duquel « depuis le début » passe par année.
  static const int maxMonthlyBars = 24;

  final StatsRange range;
  final StatsGranularity granularity;

  /// Début de chaque barre du graphique, dans l'ordre.
  List<DateTime> get bucketStarts {
    final starts = <DateTime>[];
    var cursor = range.start;
    while (cursor.isBefore(range.end)) {
      starts.add(cursor);
      cursor = switch (granularity) {
        StatsGranularity.hour => DateTime(
          cursor.year,
          cursor.month,
          cursor.day,
          cursor.hour + 1,
        ),
        StatsGranularity.day => DateTime(
          cursor.year,
          cursor.month,
          cursor.day + 1,
        ),
        StatsGranularity.month => DateTime(cursor.year, cursor.month + 1),
        StatsGranularity.year => DateTime(cursor.year + 1),
      };
    }
    return starts;
  }

  @override
  bool operator ==(Object other) =>
      other is StatsWindow &&
      other.range == range &&
      other.granularity == granularity;

  @override
  int get hashCode => Object.hash(range, granularity);
}

/// Temps d'écoute d'une barre du graphique.
final class StatsBucket {
  const StatsBucket(this.start, this.listened);

  final DateTime start;
  final Duration listened;
}

/// Résumé d'une période : totaux et graphique (une barre par intervalle,
/// y compris les intervalles sans écoute).
final class ListeningSummary {
  const ListeningSummary({
    required this.listened,
    required this.plays,
    required this.buckets,
  });

  /// Construit le résumé à partir des totaux par intervalle calculés en
  /// SQL ([listenedByBucket], indexé par début d'intervalle).
  factory ListeningSummary.fromBuckets(
    StatsWindow window, {
    required Duration listened,
    required int plays,
    required Map<DateTime, Duration> listenedByBucket,
  }) => ListeningSummary(
    listened: listened,
    plays: plays,
    buckets: [
      for (final start in window.bucketStarts)
        StatsBucket(start, listenedByBucket[start] ?? Duration.zero),
    ],
  );

  final Duration listened;
  final int plays;
  final List<StatsBucket> buckets;

  bool get isEmpty => plays == 0;
}

/// Catégorie d'un classement.
enum TopCategory { tracks, artists, albums }

/// Critère d'un classement.
enum TopMetric { plays, duration }

/// Élément d'un classement : morceau, artiste ou album.
final class TopItem {
  const TopItem({
    required this.id,
    required this.title,
    required this.plays,
    required this.listened,
    this.subtitle,
    this.artworkPath,
    this.track,
  });

  /// Identifiant du morceau, de l'artiste ou de l'album.
  final int id;
  final String title;

  /// Artiste d'un morceau ou d'un album.
  final String? subtitle;
  final String? artworkPath;
  final int plays;
  final Duration listened;

  /// Morceau classé (catégorie morceaux uniquement).
  final Track? track;
}
