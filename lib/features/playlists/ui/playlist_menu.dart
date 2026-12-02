import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/playlist_dialogs.dart';
import 'package:melodix/features/queue/ui/collection_queue_menu.dart';

/// Crée une playlist après saisie de son nom.
Future<void> createPlaylist(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final name = await showPlaylistNameDialog(
    context,
    title: l10n.playlistNewTitle,
    confirmLabel: l10n.playlistCreate,
  );
  if (name == null || !context.mounted) {
    return;
  }
  await _guard(context, (controller) => controller.create(name));
}

/// Exécute une commande des playlists ; un échec est signalé par un
/// message.
Future<void> _guard(
  BuildContext context,
  Future<void> Function(PlaylistsController controller) action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    await action(
      ProviderScope.containerOf(
        context,
        listen: false,
      ).read(playlistsControllerProvider.notifier),
    );
  } on Failure {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.playlistError)));
  }
}

enum _PlaylistAction { playNext, addToEnd, rename, delete }

/// Menu ⋮ d'une playlist : lire ensuite, ajouter à la fin, renommer,
/// supprimer (avec confirmation). [onDeleted] est appelé après la
/// suppression (par exemple pour quitter l'écran de détail).
class PlaylistMenuButton extends StatelessWidget {
  const PlaylistMenuButton({required this.playlist, this.onDeleted, super.key});

  final Playlist playlist;
  final VoidCallback? onDeleted;

  Future<void> _run(BuildContext context, _PlaylistAction action) async {
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case _PlaylistAction.playNext || _PlaylistAction.addToEnd:
        await _queue(
          context,
          action == _PlaylistAction.playNext
              ? QueuePlacement.next
              : QueuePlacement.end,
        );
      case _PlaylistAction.rename:
        final name = await showPlaylistNameDialog(
          context,
          title: l10n.playlistRename,
          confirmLabel: l10n.playlistRename,
          initialName: playlist.name,
        );
        if (name != null && context.mounted) {
          await _guard(
            context,
            (controller) => controller.rename(playlist.id, name),
          );
        }
      case _PlaylistAction.delete:
        if (await confirmDeletePlaylist(context, playlist.name) &&
            context.mounted) {
          onDeleted?.call();
          await _guard(context, (controller) => controller.delete(playlist.id));
        }
    }
  }

  /// Les entrées sont relues en base : le menu peut être ouvert depuis la
  /// liste des playlists, où elles ne sont pas chargées.
  Future<void> _queue(BuildContext context, QueuePlacement placement) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      final entries = await ProviderScope.containerOf(
        context,
        listen: false,
      ).read(playlistRepositoryProvider).watchEntries(playlist.id).first;
      if (context.mounted) {
        await queueCollection(context, [
          for (final entry in entries) entry.track,
        ], placement);
      }
    } on Failure {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<_PlaylistAction>(
      tooltip: l10n.playlistOptions,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => unawaited(_run(context, action)),
      itemBuilder: (context) => [
        if (playlist.trackCount > 0) ...[
          ...queueMenuItems(
            l10n,
            next: _PlaylistAction.playNext,
            end: _PlaylistAction.addToEnd,
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          value: _PlaylistAction.rename,
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.playlistRename),
          ),
        ),
        PopupMenuItem(
          value: _PlaylistAction.delete,
          child: ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(l10n.playlistDelete),
          ),
        ),
      ],
    );
  }
}
