import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/artwork_mosaic.dart';
import 'package:melodix/features/library/ui/widgets/collection_hero.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/library/ui/widgets/track_tile.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Collection de morceaux en lecture seule (favoris, playlists système) :
/// carte d'en-tête puis liste paresseuse à hauteur fixe.
class TrackCollectionList extends ConsumerWidget {
  const TrackCollectionList({
    required this.tracks,
    required this.label,
    required this.title,
    required this.badge,
    this.subtitleOf,
    super.key,
  });

  final List<Track> tracks;
  final String label;
  final String title;
  final IconData badge;

  /// Remplace le sous-titre « artiste • album » d'un morceau.
  final String Function(Track track)? subtitleOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentId = ref.watch(currentTrackIdProvider);
    final playing = ref.watch(isPlayingProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final total = tracks.fold(
      Duration.zero,
      (sum, track) => sum + track.duration,
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CollectionHero(
            artwork: ArtworkMosaic(
              paths: ArtworkMosaic.pathsOf(tracks),
              size: 96,
              badge: badge,
            ),
            label: label,
            title: title,
            details:
                '${l10n.trackCount(tracks.length)} • '
                '${LibraryFormat.totalDuration(total, l10n)}',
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
              subtitle: subtitleOf?.call(track),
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
