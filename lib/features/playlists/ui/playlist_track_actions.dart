import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';
import 'package:melodix/features/playlists/ui/add_to_playlist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playlist_track_actions.g.dart';

/// Actions de morceau apportées par les playlists (F4).
@Riverpod(keepAlive: true)
List<TrackAction> playlistTrackActions(Ref ref) => [
  TrackAction(
    id: 'playlists.add',
    order: 300,
    icon: Icons.playlist_add,
    label: (l10n) => l10n.trackActionAddToPlaylist,
    onSelected: (context, track, _) =>
        unawaited(addTracksToPlaylist(context, [track])),
  ),
  TrackAction(
    id: 'playlists.remove',
    order: 310,
    icon: Icons.playlist_remove,
    label: (l10n) => l10n.trackActionRemoveFromPlaylist,
    isVisible: (track, origin) =>
        origin.playlistId != null && origin.playlistPosition != null,
    onSelected: (context, track, origin) => unawaited(
      _remove(context, track, origin.playlistId!, origin.playlistPosition!),
    ),
  ),
];

Future<void> _remove(
  BuildContext context,
  Track track,
  int playlistId,
  int position,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final controller = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(playlistsControllerProvider.notifier);
  try {
    await controller.removeEntry(playlistId, position);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.playlistTrackRemoved(track.title))),
      );
  } on Failure {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.playlistError)));
  }
}
