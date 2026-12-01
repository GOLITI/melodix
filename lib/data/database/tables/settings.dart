import 'package:drift/drift.dart';

/// Paramètres de l'application, en paires clé-valeur.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
