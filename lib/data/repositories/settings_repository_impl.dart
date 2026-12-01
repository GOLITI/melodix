import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/settings_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_repository_impl.g.dart';

/// [SettingsRepository] adossé à la table drift `settings`.
final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._dao);

  final SettingsDao _dao;

  @override
  Future<String?> read(String key) => guardFailure(
    'Lecture d’un paramètre impossible',
    () => _dao.readValue(key),
  );

  @override
  Stream<String?> watch(String key) => guardFailureStream(
    'Observation d’un paramètre impossible',
    _dao.watchValue(key),
  );

  @override
  Future<void> write(String key, String value) => guardFailure(
    'Écriture d’un paramètre impossible',
    () => _dao.writeValue(key, value),
  );
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepositoryImpl(ref.watch(appDatabaseProvider).settingsDao);
