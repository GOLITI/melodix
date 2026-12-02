import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/features/library/ui/widgets/track_collection_list.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';

/// Playlist système « Récemment ajoutés », calculée par requête.
class RecentlyAddedScreen extends ConsumerWidget {
  const RecentlyAddedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.recentlyAdded),
      ),
      body: AsyncValueView(
        value: ref.watch(recentlyAddedProvider),
        onRetry: () => ref.invalidate(recentlyAddedProvider),
        data: (tracks) => tracks.isEmpty
            ? StateMessage(icon: Icons.schedule, title: l10n.recentlyAddedEmpty)
            : TrackCollectionList(
                tracks: tracks,
                label: l10n.playlistSystemLabel,
                title: l10n.recentlyAdded,
                badge: Icons.schedule,
              ),
      ),
    );
  }
}
