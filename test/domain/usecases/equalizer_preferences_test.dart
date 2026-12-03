import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/usecases/equalizer_preferences.dart';

import '../../helpers/equalizer_fakes.dart';
import '../../helpers/fake_settings_repository.dart';

void main() {
  const rock = EqualizerSettings(enabled: true, preset: EqualizerPreset.rock);

  test('enregistrement puis relecture', () async {
    final settings = FakeSettingsRepository();
    final preferences = EqualizerPreferences(settings, FakeEqualizerPort());
    expect(await preferences.load(), EqualizerSettings.initial);

    await preferences.save(rock);
    expect(await preferences.load(), rock);
    expect(await settings.read(SettingKeys.equalizer), rock.toStorageValue());
  });

  test('application : gains seulement une fois les bandes connues', () async {
    final port = FakeEqualizerPort();
    final preferences = EqualizerPreferences(FakeSettingsRepository(), port);

    await preferences.apply(rock);
    expect(port.enabled, isTrue);
    expect(port.gains, isNull);

    port.connect(FakeEqualizerPort.fiveBands);
    await preferences.apply(rock);
    expect(port.gains, [5, 3, -2, 3, 5]);
  });

  test('restauration au démarrage, dès que les bandes sont connues', () async {
    final settings = FakeSettingsRepository({
      SettingKeys.equalizer: rock.toStorageValue(),
    });
    final port = FakeEqualizerPort();
    final restored = EqualizerPreferences(settings, port).restore();
    await pumpEventQueue();
    expect(port.enabled, isTrue);
    expect(port.gains, isNull);

    // Réglage changé avant que les bandes soient connues : c'est lui qui
    // est appliqué.
    await settings.write(
      SettingKeys.equalizer,
      rock.withPreset(EqualizerPreset.vocal).toStorageValue(),
    );
    port.connect(FakeEqualizerPort.fiveBands);
    await restored;
    expect(port.gains, [-2, 1, 5, 3, 1]);
  });

  test('plateforme sans égaliseur : rien n’est appliqué', () async {
    final port = FakeEqualizerPort(isSupported: false);
    final preferences = EqualizerPreferences(FakeSettingsRepository(), port);
    await preferences.apply(rock);
    await preferences.restore();
    expect(port.enabled, isNull);
    expect(port.gains, isNull);
  });
}
