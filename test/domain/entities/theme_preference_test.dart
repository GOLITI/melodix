import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/theme_preference.dart';

void main() {
  group('ThemePreference.fromStorageValue', () {
    test('retrouve chaque préférence depuis sa valeur persistée', () {
      for (final preference in ThemePreference.values) {
        expect(
          ThemePreference.fromStorageValue(preference.storageValue),
          preference,
        );
      }
    });

    test('retombe sur system pour une valeur absente ou inconnue', () {
      expect(ThemePreference.fromStorageValue(null), ThemePreference.system);
      expect(ThemePreference.fromStorageValue('sepia'), ThemePreference.system);
    });
  });
}
