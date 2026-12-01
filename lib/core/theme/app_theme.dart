import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/app_color_schemes.dart';
import 'package:melodix/core/theme/app_typography.dart';
import 'package:melodix/domain/entities/theme_preference.dart';

/// Rayons de bordure du design Stitch (arrondi « ROUND_FULL »).
abstract final class AppRadius {
  /// Petites vignettes de pochette (48 px) dans les listes.
  static const double small = 12;

  /// Éléments de liste, vignettes, sélecteurs (`rounded` : 1rem).
  static const double medium = 16;

  /// Cartes et blocs de contenu (`rounded-lg` : 2rem).
  static const double large = 32;
}

/// Thèmes Material 3 de l'application, alignés sur le design Stitch.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColorSchemes.light);

  static ThemeData dark() => _build(AppColorSchemes.dark);

  static ThemeData _build(ColorScheme colorScheme) => ThemeData(
    colorScheme: colorScheme,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
