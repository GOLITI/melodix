import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// [SettingsRepository] en mémoire pour les tests.
final class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([Map<String, String>? initialValues])
    : _values = {...?initialValues};

  final Map<String, String> _values;
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Stream<String?> watch(String key) => Stream.multi((controller) {
    controller.add(_values[key]);
    final subscription = _changes.stream
        .where((changed) => changed == key)
        .listen((_) => controller.add(_values[key]));
    controller.onCancel = subscription.cancel;
  });

  /// Erreur levée par les enregistrements.
  Failure? writeError;

  @override
  Future<void> write(String key, String value) async {
    if (writeError case final failure?) {
      throw failure;
    }
    _values[key] = value;
    _changes.add(key);
  }

  Future<void> dispose() => _changes.close();
}
