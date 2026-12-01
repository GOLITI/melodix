import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/settings_dao.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SettingsRepositoryImpl(db.settingsDao);
  });
  tearDown(() => db.close());

  test('read renvoie null pour une clé absente', () async {
    expect(await repository.read('missing'), isNull);
  });

  test('write crée puis remplace la valeur', () async {
    await repository.write('theme', 'dark');
    expect(await repository.read('theme'), 'dark');

    await repository.write('theme', 'light');
    expect(await repository.read('theme'), 'light');
  });

  test('watch émet la valeur courante puis chaque changement', () async {
    final emitted = expectLater(
      repository.watch('theme'),
      emitsInOrder([null, 'dark', 'light']),
    );

    await pumpEventQueue();
    await repository.write('theme', 'dark');
    await pumpEventQueue();
    await repository.write('theme', 'light');
    await emitted;
  });

  group('erreurs SQLite converties en DatabaseFailure', () {
    late _MockSettingsDao dao;
    late SettingsRepositoryImpl failingRepository;
    final sqliteError = SqliteException(
      extendedResultCode: 10,
      message: 'disk I/O error',
    );

    setUp(() {
      dao = _MockSettingsDao();
      failingRepository = SettingsRepositoryImpl(dao);
    });

    test('read', () {
      when(() => dao.readValue(any())).thenThrow(sqliteError);

      expect(failingRepository.read('theme'), throwsA(isA<DatabaseFailure>()));
    });

    test('write', () {
      when(() => dao.writeValue(any(), any())).thenThrow(sqliteError);

      expect(
        failingRepository.write('theme', 'dark'),
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('watch', () {
      when(() => dao.watchValue(any()))
          .thenAnswer((_) => Stream.error(sqliteError));

      expect(
        failingRepository.watch('theme'),
        emitsError(isA<DatabaseFailure>()),
      );
    });
  });
}

class _MockSettingsDao extends Mock implements SettingsDao {}
