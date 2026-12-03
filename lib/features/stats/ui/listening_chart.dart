import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/features/stats/ui/stats_format.dart';

/// Graphique en barres des minutes écoutées par intervalle (ambre).
class ListeningChart extends StatelessWidget {
  const ListeningChart({
    required this.summary,
    required this.window,
    super.key,
  });

  final ListeningSummary summary;
  final StatsWindow window;

  static const double height = 180;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final buckets = summary.buckets;
    final step = StatsFormat.axisStep(buckets.length);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = (constraints.maxWidth / buckets.length * 0.55).clamp(
            2.0,
            20.0,
          );
          return BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(meta.formattedValue, style: labelStyle),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index % step != 0 || index >= buckets.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          StatsFormat.axisLabel(
                            buckets[index].start,
                            window,
                            buckets.length,
                            locale,
                          ),
                          style: labelStyle,
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => colors.inverseSurface,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                        l10n.statsChartValue(
                          StatsFormat.barLabel(
                            buckets[group.x].start,
                            window,
                            locale,
                          ),
                          rod.toY.round(),
                        ),
                        TextStyle(color: colors.onInverseSurface),
                      ),
                ),
              ),
              barGroups: [
                for (var index = 0; index < buckets.length; index++)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: buckets[index].listened.inSeconds / 60,
                        color: colors.secondary,
                        width: barWidth,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
