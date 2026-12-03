import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/features/history/controllers/history_controllers.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_collection_list.dart';

/// Playlist système « Récemment écoutés », calculée depuis l'historique.
class RecentlyPlayedScreen extends ConsumerWidget {
  const RecentlyPlayedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.recentlyPlayed),
      ),
      body: AsyncValueView(
        value: ref.watch(recentlyPlayedProvider),
        onRetry: () => ref.invalidate(recentlyPlayedProvider),
        data: (tracks) => tracks.isEmpty
            ? StateMessage(
                icon: Icons.history,
                title: l10n.recentlyPlayedEmpty,
                body: l10n.historyEmptyBody,
              )
            : TrackCollectionList(
                tracks: tracks,
                label: l10n.playlistSystemLabel,
                title: l10n.recentlyPlayed,
                badge: Icons.history,
              ),
      ),
    );
  }
}

/// Playlist système « Plus écoutés » : morceaux par nombre d'écoutes.
class MostPlayedScreen extends ConsumerWidget {
  const MostPlayedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.mostPlayed),
      ),
      body: AsyncValueView(
        value: ref.watch(mostPlayedProvider),
        onRetry: () => ref.invalidate(mostPlayedProvider),
        data: (counts) {
          if (counts.isEmpty) {
            return StateMessage(
              icon: Icons.trending_up,
              title: l10n.recentlyPlayedEmpty,
              body: l10n.historyEmptyBody,
            );
          }
          final countOf = {
            for (final count in counts) count.track.id: count.count,
          };
          return TrackCollectionList(
            tracks: [for (final count in counts) count.track],
            label: l10n.playlistSystemLabel,
            title: l10n.mostPlayed,
            badge: Icons.trending_up,
            subtitleOf: (track) =>
                '${l10n.playCount(countOf[track.id] ?? 0)} • '
                '${LibraryFormat.artist(track.artistName, l10n)}',
          );
        },
      ),
    );
  }
}
