import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';

/// Cœur d'un morceau : plein et ambre s'il est favori. Synchronisé en temps
/// réel avec tous les autres cœurs du même morceau.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({required this.trackId, this.iconSize, super.key});

  final int trackId;
  final double? iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final favorite = ref.watch(isFavoriteProvider(trackId));
    return IconButton(
      tooltip: favorite ? l10n.favoriteRemove : l10n.favoriteAdd,
      isSelected: favorite,
      iconSize: iconSize,
      icon: Icon(Icons.favorite_border, color: colors.onSurfaceVariant),
      selectedIcon: Icon(Icons.favorite, color: colors.secondary),
      onPressed: () => unawaited(toggleFavorite(context, trackId)),
    );
  }
}

/// Bascule le favori de [trackId] ; un échec est signalé par un message.
/// Retourne le nouvel état, ou `null` en cas d'échec.
Future<bool?> toggleFavorite(BuildContext context, int trackId) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context);
  try {
    return await ProviderScope.containerOf(
      context,
      listen: false,
    ).read(favoritesControllerProvider.notifier).toggle(trackId);
  } on Failure {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.favoriteError)));
    return null;
  }
}
