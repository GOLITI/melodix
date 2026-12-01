import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/domain/usecases/set_theme_preference.dart';
import 'package:melodix/domain/usecases/watch_theme_preference.dart';

import '../../helpers/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;

  setUp(() => repository = FakeSettingsRepository());
  tearDown(() => repository.dispose());

  test('WatchThemePreference émet system tant que rien n’est persisté', () {
    expect(WatchThemePreference(repository)(), emits(ThemePreference.system));
  });

  test('SetThemePreference persiste la valeur sous la clé du thème', () async {
    await SetThemePreference(repository)(ThemePreference.dark);

    expect(await repository.read(SettingKeys.themePreference), 'dark');
  });

  test('WatchThemePreference émet chaque nouvelle préférence', () async {
    final emitted = expectLater(
      WatchThemePreference(repository)(),
      emitsInOrder([
        ThemePreference.system,
        ThemePreference.light,
        ThemePreference.dark,
      ]),
    );

    await pumpEventQueue();
    await SetThemePreference(repository)(ThemePreference.light);
    await SetThemePreference(repository)(ThemePreference.dark);
    await emitted;
  });
}
