import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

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
            : _FavoritesList(tracks: tracks),
      ),
    );
  }
}

class _FavoritesList extends ConsumerWidget {
  const _FavoritesList({required this.tracks});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _FavoritesHero(
            tracks: tracks,
            onPlayAll: () => unawaited(controller.playTracks(tracks, 0)),
            onShuffle: () => unawaited(controller.playShuffled(tracks)),
          ),
        ),
        SliverFixedExtentList.builder(
          itemExtent: TrackTile.extent,
          itemCount: tracks.length,
          itemBuilder: (context, index) {
            final track = tracks[index];
            return TrackTile(
              key: ValueKey(track.id),
              track: track,
              isCurrent: track.id == currentId,
              isPlaying: playing,
              onTap: () => unawaited(controller.playTracks(tracks, index)),
              onShowActions: () =>
                  unawaited(showTrackActionsSheet(context, track)),
            );
          },
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }
}

/// Carte « Coup de cœur » : mosaïque, titre, nombre et durée, commandes.
class _FavoritesHero extends StatelessWidget {
  const _FavoritesHero({
    required this.tracks,
    required this.onPlayAll,
    required this.onShuffle,
  });

  final List<Track> tracks;
  final VoidCallback onPlayAll;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = tracks.fold(
      Duration.zero,
      (sum, track) => sum + track.duration,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.small),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _ArtworkMosaic(tracks: tracks),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.favoritesHeroLabel.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          l10n.favoritesHeroTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.trackCount(tracks.length)} • '
                          '${LibraryFormat.totalDuration(total, l10n)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.secondary,
                        foregroundColor: colors.onSecondary,
                        minimumSize: const Size.fromHeight(48),
                        shape: buttonShape,
                      ),
                      onPressed: onPlayAll,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.playAll),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.surfaceContainerHighest,
                        foregroundColor: colors.onSurface,
                        minimumSize: const Size.fromHeight(48),
                        shape: buttonShape,
                      ),
                      onPressed: onShuffle,
                      icon: const Icon(Icons.shuffle),
                      label: Text(l10n.playerShuffle),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mosaïque des pochettes des quatre derniers albums favoris, cœur ambre
/// au centre.
class _ArtworkMosaic extends StatelessWidget {
  const _ArtworkMosaic({required this.tracks});

  static const double _size = 96;

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final paths = <String?>[];
    final seenAlbums = <int>{};
    for (final track in tracks) {
      if (seenAlbums.add(track.albumId)) {
        paths.add(track.artworkPath);
      }
      if (paths.length == 4) {
        break;
      }
    }
    const tile = _size / 2;
    return SizedBox.square(
      dimension: _size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Stack(
            children: [
              if (paths.length < 4)
                Positioned.fill(
                  child: Artwork(
                    path: paths.first,
                    size: _size,
                    borderRadius: BorderRadius.zero,
                  ),
                )
              else
                Wrap(
                  children: [
                    for (final path in paths)
                      Artwork(
                        path: path,
                        size: tile,
                        borderRadius: BorderRadius.zero,
                      ),
                  ],
                ),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.favorite,
                      size: 20,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
