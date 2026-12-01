import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Observe le thème choisi par l'utilisateur.
final class WatchThemePreference {
  const WatchThemePreference(this._repository);

  final SettingsRepository _repository;

  Stream<ThemePreference> call() => _repository
      .watch(SettingKeys.themePreference)
      .map(ThemePreference.fromStorageValue);
}
