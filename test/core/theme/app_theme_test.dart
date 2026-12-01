import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/app_color_schemes.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/core/theme/app_typography.dart';

/// Rapport de contraste WCAG 2.x entre deux couleurs opaques.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (lighter, darker) = la > lb ? (la, lb) : (lb, la);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  for (final (name, scheme) in [
    ('clair', AppColorSchemes.light),
    ('sombre', AppColorSchemes.dark),
  ]) {
    group('palette $name', () {
      final textPairs = <String, (Color, Color)>{
        'onPrimary / primary': (scheme.onPrimary, scheme.primary),
        'onPrimaryContainer / primaryContainer': (
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
        ),
        'onSecondary / secondary': (scheme.onSecondary, scheme.secondary),
        'onSecondaryContainer / secondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'onTertiary / tertiary': (scheme.onTertiary, scheme.tertiary),
        'onTertiaryContainer / tertiaryContainer': (
          scheme.onTertiaryContainer,
          scheme.tertiaryContainer,
        ),
        'onError / error': (scheme.onError, scheme.error),
        'onErrorContainer / errorContainer': (
          scheme.onErrorContainer,
          scheme.errorContainer,
        ),
        'onSurface / surface': (scheme.onSurface, scheme.surface),
        'onSurfaceVariant / surface': (scheme.onSurfaceVariant, scheme.surface),
        'onSurface / surfaceContainerHighest': (
          scheme.onSurface,
          scheme.surfaceContainerHighest,
        ),
        'onSurfaceVariant / surfaceContainerHighest': (
          scheme.onSurfaceVariant,
          scheme.surfaceContainerHighest,
        ),
        'primary / surface': (scheme.primary, scheme.surface),
      };

      textPairs.forEach((label, pair) {
        test('$label atteint 4,5:1 (WCAG AA)', () {
          expect(contrastRatio(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        });
      });

      test('outline / surface atteint 3:1 (composants)', () {
        expect(
          contrastRatio(scheme.outline, scheme.surface),
          greaterThanOrEqualTo(3),
        );
      });
    });
  }

  test('les thèmes utilisent la palette Stitch et Roboto Flex', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.colorScheme, AppColorSchemes.light);
    expect(dark.colorScheme, AppColorSchemes.dark);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.textTheme.bodyMedium?.fontFamily, AppTypography.fontFamily);
    expect(dark.textTheme.titleLarge?.fontFamily, AppTypography.fontFamily);
  });

  test('la graisse est appliquée sur l’axe wght de la police variable', () {
    final titleMedium = AppTypography.textTheme.titleMedium!;

    expect(titleMedium.fontWeight, FontWeight.w600);
    expect(titleMedium.fontVariations, [const FontVariation.weight(600)]);
  });
}
