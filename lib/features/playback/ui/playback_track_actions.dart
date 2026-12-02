import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playback_track_actions.g.dart';

/// Actions de morceau apportées par la lecture (F2), en tête de feuille.
@Riverpod(keepAlive: true)
List<TrackAction> playbackTrackActions(Ref ref) => [
  TrackAction(
    id: 'playback.playNext',
    order: 100,
    icon: Icons.playlist_play,
    label: (l10n) => l10n.trackActionPlayNext,
    onSelected: (context, track, _) => _run(
      context,
      track,
      (controller) => controller.playNext(track),
      (l10n) => l10n.addedPlayNext(track.title),
    ),
  ),
  TrackAction(
    id: 'playback.addToQueue',
    order: 110,
    icon: Icons.queue_music,
    label: (l10n) => l10n.trackActionAddToQueue,
    onSelected: (context, track, _) => _run(
      context,
      track,
      (controller) => controller.addToEnd(track),
      (l10n) => l10n.addedToQueue(track.title),
    ),
  ),
];

void _run(
  BuildContext context,
  Track track,
  Future<void> Function(PlayerController controller) action,
  String Function(AppLocalizations l10n) confirmation,
) {
  final controller = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(playerControllerProvider.notifier);
  unawaited(action(controller));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(confirmation(AppLocalizations.of(context)))),
    );
}
