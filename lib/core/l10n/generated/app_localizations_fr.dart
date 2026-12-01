// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Melodix';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get settingsAppearanceSection => 'Apparence';

  @override
  String get settingsThemeLabel => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get errorGeneric => 'Une erreur est survenue.';

  @override
  String get retry => 'Réessayer';
}
