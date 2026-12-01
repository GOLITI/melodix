import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Persiste le thème choisi par l'utilisateur.
final class SetThemePreference {
  const SetThemePreference(this._repository);

  final SettingsRepository _repository;

  Future<void> call(ThemePreference preference) =>
      _repository.write(SettingKeys.themePreference, preference.storageValue);
}
