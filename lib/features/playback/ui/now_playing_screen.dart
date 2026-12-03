import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_badge.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_sheet.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/playback/ui/widgets/playback_controls.dart';
import 'package:melodix/features/playback/ui/widgets/seek_bar.dart';

/// Écran plein écran du lecteur. Glisser vers le bas le ferme.
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: AppBarButton(
          icon: Icons.keyboard_arrow_down,
          tooltip: l10n.playerClose,
          onPressed: () => context.pop(),
        ),
        actions: [
          AppBarButton(
            icon: Icons.bedtime_outlined,
            tooltip: l10n.sleepTimerTitle,
            onPressed: () => unawaited(showSleepTimerSheet(context)),
          ),
          AppBarButton(
            icon: Icons.graphic_eq,
            tooltip: l10n.equalizerTitle,
            onPressed: () => unawaited(context.push(AppRoutes.equalizer)),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: AppBarButton(
              icon: Icons.queue_music,
              tooltip: l10n.queueTitle,
              onPressed: () => unawaited(context.push(AppRoutes.queue)),
            ),
          ),
        ],
      ),
      body: AsyncValueView(
        value: ref.watch(playerControllerProvider),
        onRetry: () => ref.invalidate(playerControllerProvider),
        data: (info) => info.currentTrack == null
            ? StateMessage(
                icon: Icons.music_off_outlined,
                title: l10n.nothingPlaying,
                body: l10n.nothingPlayingBody,
              )
            : GestureDetector(
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 400) {
                    context.pop();
                  }
                },
                child: _NowPlayingBody(info: info, track: info.currentTrack!),
              ),
      ),
    );
  }
}

class _NowPlayingBody extends StatelessWidget {
  const _NowPlayingBody({required this.info, required this.track});

  final PlaybackInfo info;
  final Track track;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final quality = [
      track.format,
      if (track.bitrateKbps case final kbps?) l10n.bitrateValue(kbps),
    ].join(' · ');
    final artwork = Center(
      child: Artwork(
        path: track.artworkPath,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                track.title,
                style: theme.textTheme.headlineSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            FavoriteButton(trackId: track.id, iconSize: 28),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () =>
                unawaited(context.push(AppRoutes.album(track.albumId))),
            child: ConstrainedBox(
              // Cible tactile minimale de 48 points.
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  '${LibraryFormat.artist(track.artistName, l10n)} • '
                  '${LibraryFormat.album(track.albumTitle, l10n)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  quality,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
            ),
            const SleepTimerBadge(),
          ],
        ),
        const SizedBox(height: 16),
        SeekBar(duration: info.duration ?? track.duration),
        const SizedBox(height: 8),
        PlaybackControls(info: info),
      ],
    );
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Paysage : pochette à gauche, informations et commandes à
          // droite (défilantes si la hauteur manque encore).
          if (constraints.maxWidth > constraints.maxHeight) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(flex: 2, child: artwork),
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 3,
                    child: Center(child: SingleChildScrollView(child: details)),
                  ),
                ],
              ),
            );
          }
          // Portrait : la pochette prend la hauteur restante, les commandes
          // restent visibles sur les petits écrans.
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                Expanded(child: artwork),
                const SizedBox(height: 24),
                details,
              ],
            ),
          );
        },
      ),
    );
  }
}
