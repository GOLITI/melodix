import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/settings.dart';

part 'settings_dao.g.dart';

/// Accès à la table `settings`.
@DriftAccessor(tables: [Settings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.attachedDatabase);

  SimpleSelectStatement<$SettingsTable, SettingRow> _byKey(String key) =>
      select(settings)..where((row) => row.key.equals(key));

  Future<String?> readValue(String key) =>
      _byKey(key).map((row) => row.value).getSingleOrNull();

  Stream<String?> watchValue(String key) =>
      _byKey(key).map((row) => row.value).watchSingleOrNull().distinct();

  Future<void> writeValue(String key, String value) => into(settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
