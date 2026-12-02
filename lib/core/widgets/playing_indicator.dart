import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Trois barres verticales qui montent et descendent pendant la lecture,
/// figées en pause. Fixes aussi quand l'utilisateur a désactivé les
/// animations (accessibilité).
class PlayingIndicator extends StatefulWidget {
  const PlayingIndicator({
    required this.animating,
    this.size = 16,
    this.color,
    super.key,
  });

  final bool animating;
  final double size;

  /// Par défaut, la couleur `secondary` du thème.
  final Color? color;

  @override
  State<PlayingIndicator> createState() => _PlayingIndicatorState();
}

class _PlayingIndicatorState extends State<PlayingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Hauteurs relatives des barres à l'arrêt.
  static const List<double> _restHeights = [0.5, 1, 0.7];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlayingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final run = widget.animating && !MediaQuery.disableAnimationsOf(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _height(int bar) {
    if (!_controller.isAnimating) {
      return _restHeights[bar];
    }
    // Trois sinusoïdes déphasées : les barres ne bougent pas ensemble.
    final phase = _controller.value * 2 * math.pi + bar * 2.1;
    return 0.3 + 0.7 * (0.5 + 0.5 * math.sin(phase));
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.secondary;
    final barWidth = widget.size / 4;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var bar = 0; bar < 3; bar++)
                Container(
                  width: barWidth,
                  height: widget.size * _height(bar),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(barWidth / 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
