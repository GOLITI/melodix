import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/settings_dao.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_repository_impl.g.dart';

/// [SettingsRepository] adossé à la table drift `settings`.
final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._dao);

  final SettingsDao _dao;

  @override
  Future<String?> read(String key) =>
      _guard('Lecture d’un paramètre impossible', () => _dao.readValue(key));

  @override
  Stream<String?> watch(String key) => _dao
      .watchValue(key)
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stackTrace, sink) => sink.addError(
            _toFailure(
              'Observation d’un paramètre impossible',
              error,
              stackTrace,
            ),
            stackTrace,
          ),
        ),
      );

  @override
  Future<void> write(String key, String value) => _guard(
    'Écriture d’un paramètre impossible',
    () => _dao.writeValue(key, value),
  );

  Future<T> _guard<T>(String message, Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error, stackTrace) {
      throw _toFailure(message, error, stackTrace);
    }
  }

  Failure _toFailure(String message, Object error, StackTrace stackTrace) {
    if (error is Failure) {
      return error;
    }
    appLogger.e(message, error: error, stackTrace: stackTrace);
    return DatabaseFailure(message);
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepositoryImpl(ref.watch(appDatabaseProvider).settingsDao);
