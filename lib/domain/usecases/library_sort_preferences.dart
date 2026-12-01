import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Tri persisté d'une liste de la bibliothèque (un par onglet).
final class LibrarySortPreference<F extends Enum> {
  const LibrarySortPreference({
    required this._settings,
    required this.key,
    required this.fields,
    required this.fallback,
  });

  final SettingsRepository _settings;

  /// Clé du paramètre.
  final String key;
  final List<F> fields;
  final LibrarySort<F> fallback;

  Stream<LibrarySort<F>> watch() => _settings
      .watch(key)
      .map(
        (value) => LibrarySort.fromStorageValue(
          value,
          fields: fields,
          fallback: fallback,
        ),
      );

  Future<void> save(LibrarySort<F> sort) =>
      _settings.write(key, sort.storageValue);
}
