import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Commandes de Now Playing : aléatoire, précédent, lecture/pause,
/// suivant, répétition. Les modes actifs sont mis en couleur et marqués
/// d'un point.
class PlaybackControls extends ConsumerWidget {
  const PlaybackControls({required this.info, super.key});

  final PlaybackInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final controller = ref.read(playerControllerProvider.notifier);
    final repeatLabel = switch (info.repeatMode) {
      PlaybackRepeat.off => l10n.playerRepeatOff,
      PlaybackRepeat.all => l10n.playerRepeatAll,
      PlaybackRepeat.one => l10n.playerRepeatOne,
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ModeButton(
          icon: Icons.shuffle,
          tooltip: l10n.playerShuffle,
          active: info.shuffle,
          onPressed: () => unawaited(controller.toggleShuffle()),
        ),
        IconButton(
          iconSize: 36,
          tooltip: l10n.playerPrevious,
          icon: const Icon(Icons.skip_previous),
          onPressed: () => unawaited(controller.previous()),
        ),
        SizedBox.square(
          dimension: 76,
          child: IconButton.filled(
            iconSize: 40,
            style: IconButton.styleFrom(
              backgroundColor: colors.secondary,
              foregroundColor: colors.onSecondary,
            ),
            tooltip: info.isPlaying ? l10n.playerPause : l10n.playerPlay,
            icon: Icon(info.isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: () => unawaited(controller.togglePlayPause()),
          ),
        ),
        IconButton(
          iconSize: 36,
          tooltip: l10n.playerNext,
          icon: const Icon(Icons.skip_next),
          onPressed: () => unawaited(controller.next()),
        ),
        _ModeButton(
          icon: info.repeatMode == PlaybackRepeat.one
              ? Icons.repeat_one
              : Icons.repeat,
          tooltip: repeatLabel,
          active: info.repeatMode != PlaybackRepeat.off,
          onPressed: () => unawaited(controller.cycleRepeat()),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = active ? colors.secondary : colors.onSurfaceVariant;
    return Semantics(
      toggled: active,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: tooltip,
            isSelected: active,
            icon: Icon(icon, color: color),
            onPressed: onPressed,
          ),
          AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: 4),
            ),
          ),
        ],
      ),
    );
  }
}
