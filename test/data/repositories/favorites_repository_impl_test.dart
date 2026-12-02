import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/favorites_dao.dart';
import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late FavoritesRepositoryImpl favorites;
  var now = DateTime(2026, 12, 1, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 1, 10);
    library = LibraryRepositoryImpl(db.libraryDao, clock: () => now);
    favorites = FavoritesRepositoryImpl(db.favoritesDao, clock: () => now);
  });
  tearDown(() => db.close());

  /// Indexe les fichiers et retourne les morceaux par chemin.
  Future<Map<String, Track>> index(List<String> paths) async {
    await library.saveTracks([
      for (final path in paths) buildMetadata(path, title: path),
    ]);
    final tracks = await library
        .watchTracks(const LibrarySort(TrackSortField.title))
        .first;
    return {for (final track in tracks) track.filePath: track};
  }

  test('ajout, retrait et ordre du plus récent au plus ancien', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3']);
    final a = tracks['/m/a.mp3']!;
    final b = tracks['/m/b.mp3']!;

    await favorites.setFavorite(a.id, isFavorite: true);
    now = DateTime(2026, 12, 2);
    await favorites.setFavorite(b.id, isFavorite: true);

    expect(await favorites.watchFavoriteIds().first, {a.id, b.id});
    expect(
      [for (final track in await favorites.watchFavorites().first) track.id],
      [b.id, a.id],
    );

    await favorites.setFavorite(b.id, isFavorite: false);
    expect(await favorites.watchFavoriteIds().first, {a.id});
  });

  test('ajout idempotent : la date d’ajout d’origine est conservée', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3']);
    final a = tracks['/m/a.mp3']!;
    final b = tracks['/m/b.mp3']!;
    await favorites.setFavorite(a.id, isFavorite: true);
    now = DateTime(2026, 12, 2);
    await favorites.setFavorite(b.id, isFavorite: true);
    now = DateTime(2026, 12, 3);

    await favorites.setFavorite(a.id, isFavorite: true);

    final list = await favorites.watchFavorites().first;
    expect(list.map((track) => track.id), [b.id, a.id]);
  });

  test('le flux réémet à chaque changement', () async {
    final a = (await index(['/m/a.mp3']))['/m/a.mp3']!;

    final emitted = expectLater(
      favorites.watchFavoriteIds(),
      emitsInOrder([
        <int>{},
        {a.id},
        <int>{},
      ]),
    );
    await pumpEventQueue();
    await favorites.setFavorite(a.id, isFavorite: true);
    await pumpEventQueue();
    await favorites.setFavorite(a.id, isFavorite: false);
    await emitted;
  });

  test('les favoris survivent à un rescan', () async {
    final a = (await index(['/m/a.mp3']))['/m/a.mp3']!;
    await favorites.setFavorite(a.id, isFavorite: true);

    // Rescan : le même fichier est réenregistré (métadonnées modifiées).
    await library.saveTracks([buildMetadata('/m/a.mp3', title: 'Nouveau')]);

    final [favorite] = await favorites.watchFavorites().first;
    expect(favorite.id, a.id);
    expect(favorite.title, 'Nouveau');
  });

  test('un morceau retiré de la bibliothèque quitte les favoris', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3']);
    await favorites.setFavorite(tracks['/m/a.mp3']!.id, isFavorite: true);
    await favorites.setFavorite(tracks['/m/b.mp3']!.id, isFavorite: true);

    await library.deleteTracks(['/m/a.mp3']);

    expect(await favorites.watchFavoriteIds().first, {tracks['/m/b.mp3']!.id});
  });

  group('erreurs', () {
    late _MockFavoritesDao dao;
    late FavoritesRepositoryImpl failing;
    final sqliteError = SqliteException(
      extendedResultCode: 13,
      message: 'database or disk is full',
    );

    setUp(() {
      dao = _MockFavoritesDao();
      failing = FavoritesRepositoryImpl(dao);
    });

    test('une écriture en échec devient une DatabaseFailure', () async {
      when(() => dao.remove(any())).thenThrow(sqliteError);

      await expectLater(
        failing.setFavorite(1, isFavorite: false),
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('une erreur de flux devient une DatabaseFailure', () async {
      when(() => dao.watchFavoriteIds())
          .thenAnswer((_) => Stream.error(sqliteError));
      when(() => dao.watchFavorites())
          .thenAnswer((_) => Stream.error(sqliteError));

      await expectLater(
        failing.watchFavoriteIds(),
        emitsError(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.watchFavorites(),
        emitsError(isA<DatabaseFailure>()),
      );
    });
  });
}

class _MockFavoritesDao extends Mock implements FavoritesDao {}
