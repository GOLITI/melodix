import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/features/history/controllers/history_controllers.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Écran Historique : écoutes groupées par jour, relance d'un morceau,
/// suppression d'une écoute (glisser, avec annulation) et vidage complet.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Écoutes retirées de l'affichage en attendant la mise à jour du flux.
  final Set<int> _removed = {};

  HistoryController get _controller =>
      ref.read(historyControllerProvider.notifier);

  /// Supprime [entry] pendant le glissement ; en cas d'échec, la ligne
  /// revient en place.
  Future<bool> _delete(PlayHistoryEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _controller.delete(entry);
    } on Failure {
      _showError(messenger, l10n);
      return false;
    }
    if (mounted) {
      setState(() => _removed.add(entry.id));
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.historyRemoved(entry.track.title)),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => unawaited(_restore(entry, messenger, l10n)),
          ),
        ),
      );
    return true;
  }

  Future<void> _restore(
    PlayHistoryEntry entry,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    try {
      await _controller.restore(entry);
      if (mounted) {
        setState(() => _removed.remove(entry.id));
      }
    } on Failure {
      _showError(messenger, l10n);
    }
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.historyClearTitle),
        content: Text(l10n.historyClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.historyClear),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await _controller.clear();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.historyCleared)));
    } on Failure {
      _showError(messenger, l10n);
    }
  }

  void _showError(ScaffoldMessengerState messenger, AppLocalizations l10n) =>
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(historyDaysProvider);
    final hasEntries = history.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.navHistory),
        actions: [
          if (hasEntries)
            PopupMenuButton<void>(
              tooltip: l10n.historyMenu,
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () => unawaited(_clear()),
                  child: ListTile(
                    leading: const Icon(Icons.delete_sweep_outlined),
                    title: Text(l10n.historyClear),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
        ],
      ),
      body: AsyncValueView(
        value: history,
        onRetry: () => ref.invalidate(historyDaysProvider),
        data: (days) {
          final visible = <HistoryDay>[];
          for (final day in days) {
            final entries = [
              for (final entry in day.entries)
                if (!_removed.contains(entry.id)) entry,
            ];
            if (entries.isNotEmpty) {
              visible.add(HistoryDay(day: day.day, entries: entries));
            }
          }
          if (visible.isEmpty) {
            return StateMessage(
              icon: Icons.history,
              title: l10n.historyEmpty,
              body: l10n.historyEmptyBody,
            );
          }
          return _HistoryList(days: visible, onDelete: _delete);
        },
      ),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList({required this.days, required this.onDelete});

  final List<HistoryDay> days;

  /// Supprime l'écoute ; `false` si la suppression a échoué.
  final Future<bool> Function(PlayHistoryEntry entry) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colors = Theme.of(context).colorScheme;
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final time = DateFormat.Hm(locale);
    return CustomScrollView(
      slivers: [
        for (final day in days) ...[
          SliverToBoxAdapter(
            child: _DayHeader(_dayLabel(day.day, l10n, locale)),
          ),
          SliverFixedExtentList.builder(
            itemExtent: TrackTile.extent,
            itemCount: day.entries.length,
            itemBuilder: (context, index) {
              final entry = day.entries[index];
              final track = entry.track;
              return Dismissible(
                key: ValueKey(entry.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  padding: const EdgeInsetsDirectional.only(end: 24),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: colors.onErrorContainer,
                  ),
                ),
                confirmDismiss: (_) => onDelete(entry),
                child: TrackTile(
                  track: track,
                  swipeable: false,
                  isCurrent: track.id == currentId,
                  isPlaying: playing,
                  subtitle:
                      '${time.format(entry.playedAt.toLocal())} • '
                      '${LibraryFormat.artist(track.artistName, l10n)}',
                  onTap: () => unawaited(controller.playTracks([track], 0)),
                  onShowActions: () =>
                      unawaited(showTrackActionsSheet(context, track)),
                ),
              );
            },
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }

  static String _dayLabel(DateTime day, AppLocalizations l10n, String locale) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) {
      return l10n.historyToday;
    }
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return l10n.historyYesterday;
    }
    final format = day.year == today.year
        ? DateFormat.MMMMEEEEd(locale)
        : DateFormat.yMMMMEEEEd(locale);
    return format.format(day);
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 8),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.titleSmall?.copyWith(
            letterSpacing: 1,
            color: theme.colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
