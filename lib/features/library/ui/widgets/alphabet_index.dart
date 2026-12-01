import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/services/text_normalizer.dart';

/// Superpose à une liste un index alphabétique vertical (`#`, `A` à `Z`).
///
/// Toucher ou glisser sur l'index affiche la lettre en grand et appelle
/// [onJumpTo] avec la position du premier élément correspondant.
class AlphabetIndexOverlay extends StatefulWidget {
  const AlphabetIndexOverlay({
    required this.labels,
    required this.onJumpTo,
    required this.child,
    this.enabled = true,
    super.key,
  });

  /// Libellé de tri de chaque élément, dans l'ordre de la liste.
  final List<String> labels;
  final ValueChanged<int> onJumpTo;
  final Widget child;
  final bool enabled;

  /// Nombre minimal d'éléments pour afficher l'index.
  static const int minItems = 20;

  static const List<String> letters = [
    '#',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', //
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
  ];

  /// Position du premier élément de [labels] dont l'initiale vaut [letter],
  /// ou à défaut de la lettre suivante présente ; `null` si aucune.
  static int? firstIndexFor(String letter, List<String> labels) {
    final firstByLetter = <String, int>{};
    for (var index = 0; index < labels.length; index++) {
      firstByLetter.putIfAbsent(indexLetterOf(labels[index]), () => index);
    }
    final start = letters.indexOf(letter);
    for (var i = start < 0 ? 0 : start; i < letters.length; i++) {
      final found = firstByLetter[letters[i]];
      if (found != null) {
        return found;
      }
    }
    return labels.isEmpty ? null : labels.length - 1;
  }

  @override
  State<AlphabetIndexOverlay> createState() => _AlphabetIndexOverlayState();
}

class _AlphabetIndexOverlayState extends State<AlphabetIndexOverlay> {
  String? _active;

  void _select(double dy, double height) {
    const letters = AlphabetIndexOverlay.letters;
    final index = (dy / height * letters.length).floor().clamp(
      0,
      letters.length - 1,
    );
    final letter = letters[index];
    if (letter == _active) {
      return;
    }
    setState(() => _active = letter);
    HapticFeedback.selectionClick().ignore();
    final target = AlphabetIndexOverlay.firstIndexFor(letter, widget.labels);
    if (target != null) {
      widget.onJumpTo(target);
    }
  }

  void _release() => setState(() => _active = null);

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled ||
        widget.labels.length < AlphabetIndexOverlay.minItems) {
      return widget.child;
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final active = _active;
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 8,
          bottom: 8,
          right: 0,
          width: 28,
          child: Semantics(
            label: AppLocalizations.of(context).alphabetIndex,
            child: LayoutBuilder(
              builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (details) =>
                    _select(details.localPosition.dy, constraints.maxHeight),
                onVerticalDragUpdate: (details) =>
                    _select(details.localPosition.dy, constraints.maxHeight),
                onVerticalDragEnd: (_) => _release(),
                onTapDown: (details) =>
                    _select(details.localPosition.dy, constraints.maxHeight),
                onTapUp: (_) => _release(),
                child: ExcludeSemantics(
                  child: Column(
                    children: [
                      for (final letter in AlphabetIndexOverlay.letters)
                        Expanded(
                          child: Center(
                            child: Text(
                              letter,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: letter == active
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (active != null)
          Center(
            child: ExcludeSemantics(
              child: Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  active,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
