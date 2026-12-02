import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Filtres des morceaux, persistés pour être restaurés au redémarrage.
final class TrackFilterPreference {
  const TrackFilterPreference(this._settings);

  final SettingsRepository _settings;

  Stream<TrackFilter> watch() => _settings
      .watch(SettingKeys.trackFilter)
      .map(TrackFilter.fromStorageValue);

  Future<void> save(TrackFilter filter) =>
      _settings.write(SettingKeys.trackFilter, filter.toStorageValue());
}
