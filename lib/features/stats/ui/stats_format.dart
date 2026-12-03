import 'package:intl/intl.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/listening_stats.dart';

/// Libellés des périodes et des barres du graphique.
abstract final class StatsFormat {
  /// Titre de la période : « Cette semaine », « Novembre 2026 »…
  static String periodTitle(
    StatsPeriod period,
    int offset,
    StatsRange range,
    AppLocalizations l10n,
    String locale,
  ) {
    final start = range.start;
    return switch (period) {
      StatsPeriod.day => switch (offset) {
        0 => l10n.historyToday,
        -1 => l10n.historyYesterday,
        _ => _capitalize(DateFormat.yMMMMEEEEd(locale).format(start)),
      },
      StatsPeriod.week => switch (offset) {
        0 => l10n.statsThisWeek,
        -1 => l10n.statsLastWeek,
        _ => l10n.statsWeekOf(DateFormat.yMMMd(locale).format(start)),
      },
      StatsPeriod.month =>
        offset == 0
            ? l10n.statsThisMonth
            : _capitalize(DateFormat.yMMMM(locale).format(start)),
      StatsPeriod.year => offset == 0 ? l10n.statsThisYear : '${start.year}',
      StatsPeriod.all => l10n.statsAllTime,
    };
  }

  /// Libellé court sous une barre.
  static String axisLabel(
    DateTime start,
    StatsWindow window,
    int barCount,
    String locale,
  ) => switch (window.granularity) {
    StatsGranularity.hour => '${start.hour}',
    StatsGranularity.day =>
      barCount <= 7 ? DateFormat.E(locale).format(start) : '${start.day}',
    StatsGranularity.month =>
      barCount <= 12
          // Initiale du mois : 12 libellés tiennent sur un téléphone.
          ? DateFormat('MMMMM', locale).format(start)
          : DateFormat.MMM(locale).format(start),
    StatsGranularity.year => '${start.year}',
  };

  /// Libellé complet d'une barre (infobulle).
  static String barLabel(DateTime start, StatsWindow window, String locale) =>
      switch (window.granularity) {
        StatsGranularity.hour => DateFormat.Hm(locale).format(start),
        StatsGranularity.day => DateFormat.MMMEd(locale).format(start),
        StatsGranularity.month => DateFormat.yMMM(locale).format(start),
        StatsGranularity.year => '${start.year}',
      };

  /// Un libellé sur [axisStep] sous l'axe, pour rester lisible.
  static int axisStep(int barCount) => switch (barCount) {
    <= 12 => 1,
    24 => 6,
    _ => (barCount / 6).ceil(),
  };

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
