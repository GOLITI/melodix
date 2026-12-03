import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Réglages de l'analyse de la bibliothèque : durée minimale d'un morceau
/// et dossiers exclus.
final class LibraryScanPreferences {
  const LibraryScanPreferences(this._settings);

  /// Durée minimale par défaut d'un fichier indexé.
  static const Duration defaultMinDuration = Duration(seconds: 30);

  /// Durées minimales proposées.
  static const List<Duration> minDurationChoices = [
    Duration.zero,
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(seconds: 60),
  ];

  final SettingsRepository _settings;

  Future<Duration> minDuration() async => _parseMinDuration(
    await _settings.read(SettingKeys.libraryMinDurationSeconds),
  );

  Stream<Duration> watchMinDuration() => _settings
      .watch(SettingKeys.libraryMinDurationSeconds)
      .map(_parseMinDuration);

  Future<void> saveMinDuration(Duration duration) => _settings.write(
    SettingKeys.libraryMinDurationSeconds,
    '${duration.inSeconds}',
  );

  Future<ExcludedFolders> excludedFolders() async =>
      ExcludedFolders.fromStorageValue(
        await _settings.read(SettingKeys.libraryExcludedFolders),
      );

  Stream<ExcludedFolders> watchExcludedFolders() => _settings
      .watch(SettingKeys.libraryExcludedFolders)
      .map(ExcludedFolders.fromStorageValue);

  Future<void> saveExcludedFolders(ExcludedFolders folders) => _settings.write(
    SettingKeys.libraryExcludedFolders,
    folders.toStorageValue(),
  );

  static Duration _parseMinDuration(String? stored) {
    final seconds = int.tryParse(stored ?? '');
    return seconds == null || seconds < 0
        ? defaultMinDuration
        : Duration(seconds: seconds);
  }
}
