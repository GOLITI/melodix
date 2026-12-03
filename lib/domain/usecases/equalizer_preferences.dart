import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/domain/services/equalizer_port.dart';

/// Réglages de l'égaliseur : persistés, appliqués à l'appareil et restaurés
/// au démarrage.
final class EqualizerPreferences {
  const EqualizerPreferences(this._settings, this._equalizer);

  final SettingsRepository _settings;
  final EqualizerPort _equalizer;

  Future<EqualizerSettings> load() async => EqualizerSettings.fromStorageValue(
    await _settings.read(SettingKeys.equalizer),
  );

  Future<void> save(EqualizerSettings settings) =>
      _settings.write(SettingKeys.equalizer, settings.toStorageValue());

  /// Applique [settings] à l'appareil (gains ignorés tant que les bandes
  /// sont inconnues).
  Future<void> apply(EqualizerSettings settings) async {
    if (!_equalizer.isSupported) {
      return;
    }
    await _equalizer.setEnabled(enabled: settings.enabled);
    if (_equalizer.spec case final spec?) {
      await _equalizer.setGains(settings.gainsFor(spec));
    }
  }

  /// Réapplique les réglages enregistrés : l'activation tout de suite, les
  /// gains dès que les bandes sont connues (premier morceau chargé).
  Future<void> restore() async {
    if (!_equalizer.isSupported) {
      return;
    }
    await _equalizer.setEnabled(enabled: (await load()).enabled);
    final spec = await _equalizer.ready;
    // Relus : ils ont pu changer en attendant les bandes.
    await _equalizer.setGains((await load()).gainsFor(spec));
  }
}
