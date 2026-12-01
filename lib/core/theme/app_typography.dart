import 'package:material_ui/material_ui.dart';

/// Échelle typographique du design Stitch (Roboto Flex).
///
/// Roboto Flex est une police variable : la graisse est portée à la fois par
/// [TextStyle.fontWeight] et par l'axe `wght` de [TextStyle.fontVariations].
abstract final class AppTypography {
  static const String fontFamily = 'RobotoFlex';

  static TextTheme get textTheme => TextTheme(
    displayLarge: _style(57, 64, 400, letterSpacing: -0.25),
    displayMedium: _style(45, 52, 400),
    headlineLarge: _style(32, 40, 500),
    headlineMedium: _style(28, 36, 500),
    headlineSmall: _style(24, 32, 500),
    titleLarge: _style(20, 26, 500),
    titleMedium: _style(16, 24, 600, letterSpacing: 0.15),
    titleSmall: _style(14, 20, 600, letterSpacing: 0.1),
    bodyLarge: _style(16, 24, 400, letterSpacing: 0.5),
    bodyMedium: _style(14, 20, 400, letterSpacing: 0.25),
    bodySmall: _style(12, 16, 400, letterSpacing: 0.4),
    labelLarge: _style(14, 20, 600, letterSpacing: 0.1),
    labelMedium: _style(12, 16, 600, letterSpacing: 0.5),
    labelSmall: _style(11, 16, 500, letterSpacing: 0.5),
  );

  static TextStyle _style(
    double fontSize,
    double lineHeight,
    int weight, {
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSize,
    height: lineHeight / fontSize,
    letterSpacing: letterSpacing,
    fontWeight: FontWeight.values.firstWhere((w) => w.value == weight),
    fontVariations: [FontVariation.weight(weight.toDouble())],
  );
}
