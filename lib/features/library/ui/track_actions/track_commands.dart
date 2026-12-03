import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/track_commands_controller.dart';

/// Masque [tracks] de la bibliothèque, avec « Annuler » dans le message.
Future<void> hideTracks(BuildContext context, List<Track> tracks) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final commands = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(trackCommandsProvider.notifier);
  try {
    await commands.hide(tracks);
  } on Failure {
    _show(messenger, l10n.errorGeneric);
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          tracks.length == 1
              ? l10n.hiddenTrack(tracks.single.title)
              : l10n.hiddenTracks(tracks.length),
        ),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => unawaited(
            commands
                .unhide(tracks)
                .catchError(
                  (Object _) => _show(messenger, l10n.errorGeneric),
                  test: (error) => error is Failure,
                ),
          ),
        ),
      ),
    );
}

/// Supprime définitivement les fichiers de [tracks], après confirmation de
/// Melodix puis du système. Aucune annulation n'est possible. Retourne vrai
/// si les fichiers ont été supprimés.
Future<bool> deleteTracks(BuildContext context, List<Track> tracks) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final commands = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(trackCommandsProvider.notifier);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.delete_forever_outlined),
      title: Text(
        tracks.length == 1
            ? l10n.deleteTrackTitle(tracks.single.title)
            : l10n.deleteTracksTitle(tracks.length),
      ),
      content: Text(l10n.deleteTracksBody),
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
          child: Text(l10n.deleteConfirm),
        ),
      ],
    ),
  );
  if (confirmed != true) {
    return false;
  }
  final bool deleted;
  try {
    deleted = await commands.delete(tracks);
  } on Failure {
    _show(messenger, l10n.deleteError);
    return false;
  }
  if (deleted) {
    _show(
      messenger,
      tracks.length == 1
          ? l10n.deletedTrack(tracks.single.title)
          : l10n.deletedTracks(tracks.length),
    );
  }
  return deleted;
}

/// Partage le fichier audio de [track] ; un échec est signalé.
Future<void> shareTrack(BuildContext context, Track track) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    await ProviderScope.containerOf(
      context,
      listen: false,
    ).read(trackCommandsProvider.notifier).share(track);
  } on Failure {
    _show(messenger, l10n.shareError);
  }
}

void _show(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));
