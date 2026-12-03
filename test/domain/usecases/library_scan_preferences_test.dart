import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/usecases/library_scan_preferences.dart';

import '../../helpers/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository settings;
  late LibraryScanPreferences preferences;

  setUp(() {
    settings = FakeSettingsRepository();
    preferences = LibraryScanPreferences(settings);
  });
  tearDown(() => settings.dispose());

  test('durée minimale : 30 s par défaut, puis valeur enregistrée', () async {
    expect(await preferences.minDuration(), const Duration(seconds: 30));
    final emitted = preferences.watchMinDuration().take(2).toList();
    await pumpEventQueue();

    await preferences.saveMinDuration(Duration.zero);
    expect(await emitted, [const Duration(seconds: 30), Duration.zero]);
    expect(await settings.read(SettingKeys.libraryMinDurationSeconds), '0');

    for (final invalid in ['-5', 'abc']) {
      await settings.write(SettingKeys.libraryMinDurationSeconds, invalid);
      expect(await preferences.minDuration(), const Duration(seconds: 30));
    }
  });

  test('dossiers exclus enregistrés puis relus', () async {
    expect(await preferences.excludedFolders(), ExcludedFolders.none);
    final folders = ExcludedFolders.none.add('/storage/emulated/0/Recordings');
    final emitted = preferences.watchExcludedFolders().take(2).toList();
    await pumpEventQueue();

    await preferences.saveExcludedFolders(folders);
    expect(await preferences.excludedFolders(), folders);
    expect(await emitted, [ExcludedFolders.none, folders]);
  });
}
