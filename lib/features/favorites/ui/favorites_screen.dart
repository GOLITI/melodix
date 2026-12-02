import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';
import 'package:melodix/features/library/ui/widgets/track_collection_list.dart';

/// Écran Favoris (maquette Stitch) : carte « Coup de cœur » avec mosaïque
/// de pochettes, « Tout lire » et « Aléatoire », puis les morceaux du plus
/// récemment ajouté au plus ancien.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.navFavorites),
      ),
      body: AsyncValueView(
        value: ref.watch(favoriteTracksProvider),
        onRetry: () => ref.invalidate(favoriteTracksProvider),
        data: (tracks) => tracks.isEmpty
            ? StateMessage(
                icon: Icons.favorite_border,
                title: l10n.favoritesEmpty,
                body: l10n.favoritesEmptyBody,
              )
            : TrackCollectionList(
                tracks: tracks,
                label: l10n.favoritesHeroLabel,
                title: l10n.favoritesHeroTitle,
                badge: Icons.favorite,
              ),
      ),
    );
  }
}
