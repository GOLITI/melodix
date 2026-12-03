import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

/// Curseur de progression interactif (maquette Stitch : piste et poignée
/// ambre, temps écoulé en ambre).
///
/// Pendant le glissement, le temps affiché suit le doigt et la position du
/// lecteur est ignorée : le curseur ne saute pas. Un appui sur le temps de
/// droite bascule entre temps restant et durée totale.
class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({required this.duration, super.key});

  final Duration duration;

  /// Temps au format `02:18` (ou `1:02:18` au-delà d'une heure).
  static String format(Duration duration) {
    final text = LibraryFormat.trackDuration(duration);
    return duration.inHours == 0 && duration.inMinutes < 10 ? '0$text' : text;
  }

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  double? _dragMs;
  bool _showRemaining = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final position = ref.watch(playbackPositionProvider).value ?? Duration.zero;
    final maxMs = widget.duration.inMilliseconds.toDouble();
    final valueMs = (_dragMs ?? position.inMilliseconds.toDouble()).clamp(
      0.0,
      maxMs > 0 ? maxMs : 0.0,
    );
    final elapsed = Duration(milliseconds: valueMs.round());
    final timeStyle = theme.textTheme.labelLarge?.copyWith(
      fontFeatures: LibraryFormat.tabularFigures,
    );
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: colors.secondary,
            inactiveTrackColor: colors.surfaceContainerHighest,
            thumbColor: colors.secondary,
            overlayColor: colors.secondary.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
          ),
          child: Slider(
            value: valueMs,
            max: maxMs > 0 ? maxMs : 1,
            onChangeStart: maxMs > 0
                ? (value) => setState(() => _dragMs = value)
                : null,
            onChanged: maxMs > 0
                ? (value) => setState(() => _dragMs = value)
                : null,
            onChangeEnd: (value) {
              setState(() => _dragMs = null);
              unawaited(
                ref
                    .read(playerControllerProvider.notifier)
                    .seek(Duration(milliseconds: value.round())),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    SeekBar.format(elapsed),
                    style: timeStyle?.copyWith(color: colors.secondary),
                  ),
                ),
              ),
              Flexible(
                child: InkWell(
                  onTap: () => setState(() => _showRemaining = !_showRemaining),
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    // Cible tactile minimale de 48 points.
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _showRemaining
                                ? '-${SeekBar.format(widget.duration - elapsed)}'
                                : SeekBar.format(widget.duration),
                            style: timeStyle?.copyWith(color: colors.onSurface),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
