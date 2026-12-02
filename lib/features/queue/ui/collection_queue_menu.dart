import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Place d'une collection dans la file.
enum QueuePlacement {
  /// Juste après le morceau courant.
  next,

  /// À la fin de la file.
  end,
}

/// Place [tracks] (album, artiste, playlist) dans la file et le confirme
/// par un message.
Future<void> queueCollection(
  BuildContext context,
  List<Track> tracks,
  QueuePlacement placement,
) async {
  if (tracks.isEmpty) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final controller = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(playerControllerProvider.notifier);
  switch (placement) {
    case QueuePlacement.next:
      await controller.playNextAll(tracks);
    case QueuePlacement.end:
      await controller.addAllToEnd(tracks);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(switch (placement) {
          QueuePlacement.next => l10n.collectionPlayNext(tracks.length),
          QueuePlacement.end => l10n.collectionAddedToQueue(tracks.length),
        }),
      ),
    );
}

/// Entrées de menu « Lire ensuite » et « Ajouter à la fin ».
List<PopupMenuEntry<T>> queueMenuItems<T>(
  AppLocalizations l10n, {
  required T next,
  required T end,
}) => [
  PopupMenuItem(
    value: next,
    child: ListTile(
      leading: const Icon(Icons.playlist_play),
      title: Text(l10n.trackActionPlayNext),
    ),
  ),
  PopupMenuItem(
    value: end,
    child: ListTile(
      leading: const Icon(Icons.queue_music),
      title: Text(l10n.trackActionAddToQueue),
    ),
  ),
];

/// Menu ⋮ d'un album ou d'un artiste : lire ensuite, ajouter à la fin.
class CollectionQueueMenu extends StatelessWidget {
  const CollectionQueueMenu({required this.tracks, super.key});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<QueuePlacement>(
      tooltip: l10n.collectionQueueOptions,
      icon: const Icon(Icons.more_vert),
      enabled: tracks.isNotEmpty,
      onSelected: (placement) =>
          unawaited(queueCollection(context, tracks, placement)),
      itemBuilder: (context) => queueMenuItems(
        l10n,
        next: QueuePlacement.next,
        end: QueuePlacement.end,
      ),
    );
  }
}
