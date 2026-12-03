import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';
import 'package:melodix/features/library/ui/track_actions/track_commands.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Barre de la sélection multiple, à la place du mini lecteur : nombre de
/// morceaux sélectionnés et actions groupées (lire ensuite, ajouter à la
/// file, favoris, playlist ; masquer et supprimer dans le menu ⋮). Une
/// action réussie vide la sélection.
class SelectionBar extends ConsumerWidget {
  const SelectionBar({required this.onAddToPlaylist, super.key});

  /// Ajoute la sélection à une playlist ; retourne vrai si c'est fait.
  final Future<bool> Function(List<Track> tracks) onAddToPlaylist;

  /// Supprime la sélection ; elle est vidée une fois la suppression faite.
  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    List<Track> selection,
  ) async {
    final controller = ref.read(trackSelectionProvider.notifier);
    if (await deleteTracks(context, selection)) {
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selection = ref.watch(trackSelectionProvider);
    final controller = ref.read(trackSelectionProvider.notifier);
    final player = ref.read(playerControllerProvider.notifier);

    final messenger = ScaffoldMessenger.of(context);

    void done(String message) {
      controller.clear();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> toggleFavorites() async {
      try {
        final added = await ref
            .read(favoritesControllerProvider.notifier)
            .toggleAll([for (final track in selection) track.id]);
        done(
          added
              ? l10n.favoritesAddedCount(selection.length)
              : l10n.favoritesRemovedCount(selection.length),
        );
      } on Failure {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.favoriteError)));
      }
    }

    Widget action(IconData icon, String tooltip, VoidCallback onPressed) =>
        IconButton(
          tooltip: tooltip,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon),
          onPressed: onPressed,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
          child: Row(
            children: [
              action(Icons.close, l10n.selectionClear, controller.clear),
              Expanded(
                child: Text(
                  '${selection.length}',
                  semanticsLabel: l10n.selectionCount(selection.length),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              action(Icons.playlist_play, l10n.trackActionPlayNext, () {
                unawaited(player.playNextAll(selection));
                done(l10n.addedPlayNextCount(selection.length));
              }),
              action(Icons.queue_music, l10n.trackActionAddToQueue, () {
                unawaited(player.addAllToEnd(selection));
                done(l10n.addedToQueueCount(selection.length));
              }),
              action(
                Icons.favorite_border,
                l10n.selectionFavorites,
                () => unawaited(toggleFavorites()),
              ),
              PopupMenuButton<void>(
                tooltip: l10n.moreActions,
                icon: const Icon(Icons.more_vert),
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: () {
                      controller.clear();
                      unawaited(hideTracks(context, selection));
                    },
                    child: ListTile(
                      leading: const Icon(Icons.visibility_off_outlined),
                      title: Text(l10n.trackActionHide),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () => unawaited(_delete(context, ref, selection)),
                    child: ListTile(
                      leading: const Icon(Icons.delete_outline),
                      title: Text(l10n.trackActionDelete),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              IconButton.filled(
                tooltip: l10n.trackActionAddToPlaylist,
                style: IconButton.styleFrom(
                  backgroundColor: colors.secondary,
                  foregroundColor: colors.onSecondary,
                ),
                onPressed: () async {
                  if (await onAddToPlaylist(selection)) {
                    controller.clear();
                  }
                },
                icon: const Icon(Icons.playlist_add),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
