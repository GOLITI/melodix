import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/widgets/artwork_mosaic.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/playlist_dialogs.dart';

/// Ajoute [tracks] à une playlist choisie (ou créée) dans une feuille. Les
/// doublons sont signalés avant tout ajout ; le résultat est confirmé par
/// un message. Retourne vrai si l'opération est allée à son terme.
Future<bool> addTracksToPlaylist(
  BuildContext context,
  List<Track> tracks,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(playlistsControllerProvider.notifier);
  // Un message précédent masquerait le bas de la feuille.
  messenger.hideCurrentSnackBar();

  final choice = await showModalBottomSheet<_PlaylistChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const _PlaylistPickerSheet(),
  );
  if (choice == null || !context.mounted) {
    return false;
  }
  try {
    final target = switch (choice) {
      _ExistingPlaylist(:final playlist) => (playlist.id, playlist.name),
      _NewPlaylist() => await _createPlaylist(context, controller),
    };
    if (target == null || !context.mounted) {
      return false;
    }
    final (id, name) = target;
    final trackIds = [for (final track in tracks) track.id];
    var result = await controller.addTracks(id, trackIds);
    if (result case DuplicatesFound(:final duplicateIds, :final total)) {
      if (!context.mounted) {
        return false;
      }
      final policy = await _askDuplicatePolicy(
        context,
        name: name,
        duplicateCount: duplicateIds.length,
        total: total,
        singleTitle: tracks.length == 1 ? tracks.single.title : null,
      );
      if (policy == null) {
        return false;
      }
      result = await controller.addTracks(id, trackIds, policy: policy);
    }
    final added = switch (result) {
      TracksAdded(:final count) => count,
      DuplicatesFound() => 0,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.addedToPlaylist(added, name))),
      );
    return true;
  } on Failure {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.playlistError)));
    return false;
  }
}

Future<(int, String)?> _createPlaylist(
  BuildContext context,
  PlaylistsController controller,
) async {
  final l10n = AppLocalizations.of(context);
  final name = await showPlaylistNameDialog(
    context,
    title: l10n.playlistNewTitle,
    confirmLabel: l10n.playlistCreate,
  );
  if (name == null) {
    return null;
  }
  return (await controller.create(name), name);
}

/// Choix face aux doublons ; `null` si l'utilisateur annule.
Future<DuplicatePolicy?> _askDuplicatePolicy(
  BuildContext context, {
  required String name,
  required int duplicateCount,
  required int total,
  required String? singleTitle,
}) {
  final l10n = AppLocalizations.of(context);
  final allDuplicates = duplicateCount == total;
  return showDialog<DuplicatePolicy>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.duplicateTitle),
      content: Text(
        singleTitle != null
            ? l10n.duplicateSingleBody(singleTitle, name)
            : l10n.duplicateManyBody(duplicateCount, total, name),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        if (!allDuplicates)
          TextButton(
            onPressed: () => Navigator.of(context).pop(DuplicatePolicy.skip),
            child: Text(l10n.duplicateSkip),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(DuplicatePolicy.add),
          child: Text(l10n.duplicateAddAnyway),
        ),
      ],
    ),
  );
}

sealed class _PlaylistChoice {
  const _PlaylistChoice();
}

final class _ExistingPlaylist extends _PlaylistChoice {
  const _ExistingPlaylist(this.playlist);

  final Playlist playlist;
}

final class _NewPlaylist extends _PlaylistChoice {
  const _NewPlaylist();
}

/// Feuille de choix : « Nouvelle playlist » puis les playlists existantes.
class _PlaylistPickerSheet extends ConsumerWidget {
  const _PlaylistPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final playlists = ref.watch(playlistsProvider);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.trackActionAddToPlaylist,
                style: theme.textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondary,
                foregroundColor: theme.colorScheme.onSecondary,
                child: const Icon(Icons.add),
              ),
              title: Text(l10n.playlistNewTitle),
              onTap: () => Navigator.of(context).pop(const _NewPlaylist()),
            ),
            if (playlists.hasError)
              ListTile(
                leading: Icon(
                  Icons.error_outline,
                  color: theme.colorScheme.error,
                ),
                title: Text(l10n.errorGeneric),
              )
            else if (!playlists.hasValue)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              for (final playlist in playlists.requireValue)
                ListTile(
                  leading: ArtworkMosaic(
                    paths: playlist.artworkPaths,
                    size: 48,
                  ),
                  title: Text(
                    playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${l10n.trackCount(playlist.trackCount)} • '
                    '${LibraryFormat.totalDuration(playlist.totalDuration, l10n)}',
                  ),
                  onTap: () =>
                      Navigator.of(context).pop(_ExistingPlaylist(playlist)),
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
