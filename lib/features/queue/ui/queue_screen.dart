import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/playing_indicator.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/playlist_dialogs.dart';

/// Écran de la file d'attente (maquette Stitch) : morceau en cours, puis les
/// morceaux à suivre, réorganisables par la poignée et retirables par
/// glissement (avec annulation). Toute modification s'applique sans
/// interrompre le morceau en cours.
class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  /// Hauteur d'une ligne de la suite, marge comprise : 68 points, plus la
  /// place prise par le titre et l'artiste quand le texte est agrandi.
  static double rowExtentOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(40) + 28;

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  /// Entrées retirées à l'écran en attendant que le lecteur publie la
  /// nouvelle file (un élément glissé doit disparaître immédiatement).
  final Set<int> _removedEntryIds = {};

  PlayerController get _controller =>
      ref.read(playerControllerProvider.notifier);

  void _remove(PlaybackInfo info, int queueIndex) {
    final track = info.queue[queueIndex];
    final l10n = AppLocalizations.of(context);
    setState(() => _removedEntryIds.add(info.entryIds[queueIndex]));
    unawaited(_controller.removeAt(queueIndex));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.queueRemoved(track.title)),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => unawaited(_controller.insertAt(queueIndex, track)),
          ),
        ),
      );
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.queueClearTitle),
        content: Text(l10n.queueClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.queueClearConfirm),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _controller.clearUpcoming();
    }
  }

  Future<void> _saveAsPlaylist(List<Track> tracks) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = await showPlaylistNameDialog(
      context,
      title: l10n.queueSaveAsPlaylist,
      confirmLabel: l10n.playlistCreate,
    );
    if (name == null) {
      return;
    }
    final playlists = ref.read(playlistsControllerProvider.notifier);
    try {
      final id = await playlists.create(name);
      await playlists.addTracks(id, [
        for (final track in tracks) track.id,
      ], policy: DuplicatePolicy.add);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.queueSaved(name))));
    } on Failure {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.playlistError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = ref.watch(playerControllerProvider);
    final info = value.value;
    if (info != null) {
      // Le lecteur a publié : les entrées retirées ont disparu de la file.
      _removedEntryIds.retainAll(info.entryIds);
    }
    final hasQueue = info?.currentTrack != null;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.queueTitle),
        actions: [
          if (hasQueue)
            PopupMenuButton<_QueueAction>(
              tooltip: l10n.queueOptions,
              icon: const Icon(Icons.more_vert),
              onSelected: (action) => unawaited(switch (action) {
                _QueueAction.save => _saveAsPlaylist(info!.queue),
                _QueueAction.clear => _clear(),
              }),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _QueueAction.save,
                  child: ListTile(
                    leading: const Icon(Icons.playlist_add),
                    title: Text(l10n.queueSaveAsPlaylist),
                  ),
                ),
                PopupMenuItem(
                  value: _QueueAction.clear,
                  enabled: info!.upcoming.isNotEmpty,
                  child: ListTile(
                    leading: const Icon(Icons.clear_all),
                    title: Text(l10n.queueClear),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: AsyncValueView(
        value: value,
        onRetry: () => ref.invalidate(playerControllerProvider),
        data: (info) => info.currentTrack == null
            ? StateMessage(
                icon: Icons.queue_music,
                title: l10n.queueEmpty,
                body: l10n.queueEmptyBody,
              )
            : _QueueList(
                info: info,
                hiddenEntryIds: _removedEntryIds,
                onRemove: (index) => _remove(info, index),
              ),
      ),
    );
  }
}

enum _QueueAction { save, clear }

class _QueueList extends ConsumerWidget {
  const _QueueList({
    required this.info,
    required this.hiddenEntryIds,
    required this.onRemove,
  });

  final PlaybackInfo info;
  final Set<int> hiddenEntryIds;

  /// Retire le morceau en position de file donnée.
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(playerControllerProvider.notifier);
    final current = info.currentIndex!;
    // Positions de file des morceaux à suivre encore affichés.
    final rows = [
      for (var index = current + 1; index < info.queue.length; index++)
        if (!hiddenEntryIds.contains(info.entryIds[index])) index,
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _QueueHeader(info: info)),
        SliverToBoxAdapter(child: _SectionTitle(l10n.queueNowPlaying)),
        SliverToBoxAdapter(
          child: _CurrentRow(
            track: info.currentTrack!,
            playing: info.isPlaying,
          ),
        ),
        SliverToBoxAdapter(child: _SectionTitle(l10n.queueUpNext)),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: StateMessage(
              icon: Icons.low_priority,
              title: l10n.queueUpNextEmpty,
              body: l10n.queueUpNextEmptyBody,
            ),
          )
        else
          SliverReorderableList(
            itemExtent: QueueScreen.rowExtentOf(context),
            itemCount: rows.length,
            onReorderItem: (from, to) =>
                unawaited(controller.move(rows[from], rows[to])),
            itemBuilder: (context, row) {
              final index = rows[row];
              final track = info.queue[index];
              return Dismissible(
                key: ValueKey(info.entryIds[index]),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  padding: const EdgeInsetsDirectional.only(end: 24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Icon(
                    Icons.remove_circle_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                onDismissed: (_) => onRemove(index),
                child: _UpNextRow(
                  track: track,
                  number: row + 1,
                  reorderIndex: row,
                  onTap: () => unawaited(controller.skipTo(index)),
                  onRemove: () => onRemove(index),
                ),
              );
            },
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

/// Carte d'en-tête : titres restants et durée restante (mise à jour avec
/// la position de lecture).
class _QueueHeader extends ConsumerWidget {
  const _QueueHeader({required this.info});

  final PlaybackInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final position = ref.watch(playbackPositionProvider).value ?? Duration.zero;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
                child: const Icon(Icons.queue_music, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.queueTitle, style: theme.textTheme.titleSmall),
                    Text(
                      l10n.queueRemaining(
                        info.upcoming.length,
                        LibraryFormat.totalDuration(
                          info.remaining(position),
                          l10n,
                        ),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 6),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

/// Ligne du morceau en cours : barres animées, titre ambre, « Lecture ».
class _CurrentRow extends StatelessWidget {
  const _CurrentRow({required this.track, required this.playing});

  final Track track;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return _RowFrame(
      color: colors.surfaceContainerHighest,
      leading: _Badge(child: PlayingIndicator(animating: playing, size: 16)),
      title: Text(
        track.title,
        style: theme.textTheme.titleSmall?.copyWith(color: colors.secondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: l10n.queueCurrentSubtitle(
        LibraryFormat.artist(track.artistName, l10n),
      ),
      trailing: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          l10n.queuePlayingLabel,
          style: theme.textTheme.labelSmall?.copyWith(color: colors.secondary),
        ),
      ),
    );
  }
}

/// Ligne d'un morceau à suivre : poignée, numéro, titre, bouton retirer.
class _UpNextRow extends StatelessWidget {
  const _UpNextRow({
    required this.track,
    required this.number,
    required this.reorderIndex,
    required this.onTap,
    required this.onRemove,
  });

  final Track track;
  final int number;
  final int reorderIndex;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return _RowFrame(
      color: colors.surfaceContainer,
      onTap: onTap,
      handle: ReorderableDragStartListener(
        index: reorderIndex,
        child: Semantics(
          label: l10n.reorderHandle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Icon(Icons.drag_indicator, color: colors.outline, size: 20),
          ),
        ),
      ),
      leading: _Badge(
        child: Text(
          '$number',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontFeatures: LibraryFormat.tabularFigures,
          ),
        ),
      ),
      title: Text(
        track.title,
        style: theme.textTheme.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: LibraryFormat.artist(track.artistName, l10n),
      trailing: IconButton(
        tooltip: l10n.queueRemove,
        icon: Icon(
          Icons.remove_circle_outline,
          size: 20,
          color: colors.onSurfaceVariant,
        ),
        onPressed: onRemove,
      ),
    );
  }
}

/// Petit carré arrondi devant le titre (barres animées ou numéro).
class _Badge extends StatelessWidget {
  const _Badge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 32,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: child),
    ),
  );
}

/// Cadre commun des lignes : carte arrondie de hauteur fixe.
class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.color,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.handle,
    this.onTap,
  });

  final Color color;
  final Widget? handle;
  final Widget leading;
  final Widget title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: SizedBox(
        height: QueueScreen.rowExtentOf(context) - 4,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.small),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: handle == null ? 12 : 4,
                end: 4,
              ),
              child: Row(
                children: [
                  ?handle,
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
