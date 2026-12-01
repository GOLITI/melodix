import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/data/database/app_database.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test(
    'la version 1 créée par l’application correspond au schéma exporté',
    () async {
      final schema = await verifier.schemaAt(1);
      final database = AppDatabase(schema.newConnection());
      addTearDown(database.close);

      await verifier.migrateAndValidate(database, 1);
    },
  );

  test('chaque version de schéma exportée est connue de l’application', () {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(GeneratedHelper.versions.last, database.schemaVersion);
  });
}
