import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Mini lecteur flottant (maquette Stitch) au-dessus de la barre de
/// navigation : barre de progression ambre, pochette ronde, bouton de
/// lecture plein. Masqué tant que rien n'est en lecture ; un appui ou un
/// glissement vers le haut ouvre Now Playing.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  static const double _radius = 28;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(playerControllerProvider).value;
    final track = info?.currentTrack;
    if (info == null || track == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = ref.read(playerControllerProvider.notifier);
    void open() => unawaited(context.push(AppRoutes.nowPlaying));

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(_radius),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          label: l10n.playerOpen,
          child: InkWell(
            onTap: open,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -300) {
                  open();
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniProgress(duration: info.duration ?? track.duration),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 8, 10),
                    child: Row(
                      children: [
                        Artwork(
                          path: track.artworkPath,
                          size: 48,
                          circular: true,
                          placeholderIcon: Icons.album,
                          placeholderColor: colors.secondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      track.title,
                                      style: theme.textTheme.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_up,
                                    size: 18,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                              Text(
                                LibraryFormat.artist(track.artistName, l10n),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        FavoriteButton(trackId: track.id),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: colors.secondary,
                            foregroundColor: colors.onSecondary,
                            fixedSize: const Size.square(48),
                          ),
                          tooltip: info.isPlaying
                              ? l10n.playerPause
                              : l10n.playerPlay,
                          icon: Icon(
                            info.isPlaying ? Icons.pause : Icons.play_arrow,
                          ),
                          onPressed: () =>
                              unawaited(controller.togglePlayPause()),
                        ),
                        IconButton(
                          tooltip: l10n.playerNext,
                          icon: const Icon(Icons.skip_next),
                          onPressed: () => unawaited(controller.next()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barre de progression ambre en haut de la carte, isolée pour ne
/// redessiner qu'elle à chaque mise à jour de la position.
class _MiniProgress extends ConsumerWidget {
  const _MiniProgress({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final position = ref.watch(playbackPositionProvider).value ?? Duration.zero;
    final total = duration.inMilliseconds;
    return LinearProgressIndicator(
      value: total > 0 ? (position.inMilliseconds / total).clamp(0, 1) : 0,
      minHeight: 4,
      color: colors.secondary,
      backgroundColor: colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(2),
    );
  }
}
