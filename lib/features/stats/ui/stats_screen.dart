import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/stats/controllers/stats_controllers.dart';
import 'package:melodix/features/stats/ui/listening_chart.dart';
import 'package:melodix/features/stats/ui/stats_format.dart';

/// Écran Statistiques : période (jour à « depuis le début », navigation
/// ◀ ▶), temps d'écoute et nombre d'écoutes, graphique, classements.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(statsSummaryProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.navStats),
      ),
      body: Column(
        children: [
          const _PeriodSelector(),
          Expanded(
            child: AsyncValueView(
              value: summary,
              onRetry: () => ref.invalidate(statsSummaryProvider),
              data: (summary) => summary.isEmpty
                  ? StateMessage(
                      icon: Icons.insights,
                      title: l10n.statsEmpty,
                      body: l10n.statsEmptyBody,
                    )
                  : _StatsContent(summary: summary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Puces de période et navigation ◀ titre ▶.
class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final selection = ref.watch(statsSelectionControllerProvider);
    final controller = ref.read(statsSelectionControllerProvider.notifier);
    final now = ref.watch(statsClockProvider)();
    final labels = {
      StatsPeriod.day: l10n.statsPeriodDay,
      StatsPeriod.week: l10n.statsPeriodWeek,
      StatsPeriod.month: l10n.statsPeriodMonth,
      StatsPeriod.year: l10n.statsPeriodYear,
      StatsPeriod.all: l10n.statsPeriodAll,
    };
    final title = StatsFormat.periodTitle(
      selection.period,
      selection.offset,
      StatsWindow.of(selection.period, now, offset: selection.offset).range,
      l10n,
      locale,
    );
    final browsable = selection.period != StatsPeriod.all;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final period in StatsPeriod.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(labels[period]!),
                    selected: selection.period == period,
                    onSelected: (_) => controller.select(period),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (browsable)
                IconButton(
                  tooltip: l10n.statsPrevious,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: controller.previous,
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (browsable)
                IconButton(
                  tooltip: l10n.statsNext,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: selection.offset < 0 ? controller.next : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsContent extends ConsumerWidget {
  const _StatsContent({required this.summary});

  final ListeningSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final window = ref.watch(statsWindowProvider).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.schedule,
                label: l10n.statsListened,
                value: LibraryFormat.totalDuration(summary.listened, l10n),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                icon: Icons.headphones,
                label: l10n.statsPlays,
                value: '${summary.plays}',
              ),
            ),
          ],
        ),
        if (window != null) ...[
          _SectionTitle(l10n.statsListened),
          Card.filled(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
              child: ListeningChart(summary: summary, window: window),
            ),
          ),
        ],
        _SectionTitle(l10n.statsTop),
        const _TopSection(),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.secondary),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 24, 8, 8),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1),
        ),
      ),
    );
  }
}

/// Classements : catégorie, critère et top 10.
class _TopSection extends ConsumerWidget {
  const _TopSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selection = ref.watch(topSelectionControllerProvider);
    final controller = ref.read(topSelectionControllerProvider.notifier);
    final top = ref.watch(statsTopProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<TopCategory>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: TopCategory.tracks,
              label: Text(l10n.libraryTabTracks),
            ),
            ButtonSegment(
              value: TopCategory.artists,
              label: Text(l10n.libraryTabArtists),
            ),
            ButtonSegment(
              value: TopCategory.albums,
              label: Text(l10n.libraryTabAlbums),
            ),
          ],
          selected: {selection.category},
          onSelectionChanged: (selected) =>
              controller.category(selected.single),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SegmentedButton<TopMetric>(
            showSelectedIcon: false,
            // Compact en largeur seulement : cible tactile de 48 points.
            style: const ButtonStyle(
              visualDensity: VisualDensity(
                horizontal: VisualDensity.minimumDensity,
              ),
            ),
            segments: [
              ButtonSegment(
                value: TopMetric.plays,
                label: Text(l10n.statsPlays),
              ),
              ButtonSegment(
                value: TopMetric.duration,
                label: Text(l10n.statsByDuration),
              ),
            ],
            selected: {selection.metric},
            onSelectionChanged: (selected) =>
                controller.metric(selected.single),
          ),
        ),
        const SizedBox(height: 8),
        switch (top) {
          AsyncValue(value: final List<TopItem> items, hasValue: true) =>
            Column(
              children: [
                for (final (index, item) in items.indexed)
                  _TopRow(
                    rank: index + 1,
                    item: item,
                    category: selection.category,
                    metric: selection.metric,
                    max: items.first,
                  ),
              ],
            ),
          AsyncValue(hasError: true) => SizedBox(
            height: 280,
            child: ErrorStateView(
              onRetry: () => ref.invalidate(statsTopProvider),
            ),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}

class _TopRow extends ConsumerWidget {
  const _TopRow({
    required this.rank,
    required this.item,
    required this.category,
    required this.metric,
    required this.max,
  });

  final int rank;
  final TopItem item;
  final TopCategory category;
  final TopMetric metric;

  /// Premier du classement : sa valeur remplit la barre.
  final TopItem max;

  double _value(TopItem item) => switch (metric) {
    TopMetric.plays => item.plays.toDouble(),
    TopMetric.duration => item.listened.inSeconds.toDouble(),
  };

  void _open(BuildContext context, WidgetRef ref) {
    switch (category) {
      case TopCategory.tracks:
        if (item.track case final track?) {
          unawaited(
            ref.read(playerControllerProvider.notifier).playTracks([track], 0),
          );
        }
      case TopCategory.artists:
        unawaited(context.push(AppRoutes.artist(item.id)));
      case TopCategory.albums:
        unawaited(context.push(AppRoutes.album(item.id)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxValue = _value(max);
    final title = switch (category) {
      TopCategory.artists => LibraryFormat.artist(item.title, l10n),
      TopCategory.albums => LibraryFormat.album(item.title, l10n),
      TopCategory.tracks => item.title,
    };
    final value = switch (metric) {
      TopMetric.plays => l10n.playCount(item.plays),
      TopMetric.duration => LibraryFormat.totalDuration(item.listened, l10n),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.small),
      onTap: () => _open(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: rank == 1 ? colors.secondary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: LibraryFormat.tabularFigures,
                ),
              ),
            ),
            Artwork(
              path: item.artworkPath,
              size: 44,
              circular: category == TopCategory.artists,
              placeholderIcon: switch (category) {
                TopCategory.tracks => Icons.music_note,
                TopCategory.artists => Icons.person,
                TopCategory.albums => Icons.album,
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.subtitle case final subtitle?)
                    Text(
                      LibraryFormat.artist(subtitle, l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: maxValue == 0 ? 0 : _value(item) / maxValue,
                    minHeight: 3,
                    color: colors.secondary,
                    backgroundColor: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(
                fontFeatures: LibraryFormat.tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
