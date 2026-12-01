import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/usecases/library_sort_preferences.dart';
import 'package:melodix/domain/usecases/watch_last_scan.dart';

import '../../helpers/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository settings;

  setUp(() => settings = FakeSettingsRepository());
  tearDown(() => settings.dispose());

  test('LibrarySortPreference lit le défaut puis le tri enregistré', () async {
    final preference = LibrarySortPreference(
      settings: settings,
      key: SettingKeys.albumSort,
      fields: AlbumSortField.values,
      fallback: const LibrarySort(AlbumSortField.title),
    );
    final emitted = preference.watch().take(2).toList();

    await preference.save(
      const LibrarySort(AlbumSortField.year, ascending: false),
    );

    expect(await emitted, const [
      LibrarySort(AlbumSortField.title),
      LibrarySort(AlbumSortField.year, ascending: false),
    ]);
    expect(await settings.read(SettingKeys.albumSort), 'year:desc');
  });

  test('WatchLastScan convertit la date enregistrée', () async {
    final date = DateTime(2026, 12, 1, 10, 30);
    final emitted = WatchLastScan(settings)().take(3).toList();

    await settings.write(
      SettingKeys.libraryLastScanAt,
      date.millisecondsSinceEpoch.toString(),
    );
    await settings.write(SettingKeys.libraryLastScanAt, 'invalide');

    expect(await emitted, [null, date, null]);
  });
}
