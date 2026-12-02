import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'favorite_track_actions.g.dart';

/// Actions de morceau apportées par les favoris (F3) : une seule action,
/// dont le libellé et l'icône suivent l'état du morceau.
@Riverpod(keepAlive: true)
List<TrackAction> favoriteTrackActions(Ref ref) {
  final ids = ref.watch(favoriteIdsProvider).value ?? const <int>{};
  return [
    TrackAction(
      id: 'favorites.add',
      order: 200,
      icon: Icons.favorite_border,
      label: (l10n) => l10n.favoriteAdd,
      isVisible: (track, origin) => !ids.contains(track.id),
      onSelected: (context, track, _) =>
          _toggle(context, track.id, track.title),
    ),
    TrackAction(
      id: 'favorites.remove',
      order: 200,
      icon: Icons.favorite,
      label: (l10n) => l10n.favoriteRemove,
      isVisible: (track, origin) => ids.contains(track.id),
      onSelected: (context, track, _) =>
          _toggle(context, track.id, track.title),
    ),
  ];
}

void _toggle(BuildContext context, int trackId, String title) {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  unawaited(
    toggleFavorite(context, trackId).then((favorite) {
      if (favorite == null) {
        return;
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              favorite
                  ? l10n.favoriteAdded(title)
                  : l10n.favoriteRemoved(title),
            ),
          ),
        );
    }),
  );
}
