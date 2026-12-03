import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/favorites_dao.dart';
import 'package:melodix/data/database/daos/library_dao.dart';
import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

/// Masquage et favoris par lots (F9), sur base réelle en mémoire.
void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late FavoritesRepositoryImpl favorites;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepositoryImpl(db.libraryDao);
    favorites = FavoritesRepositoryImpl(db.favoritesDao);
  });
  tearDown(() => db.close());

  Future<List<Track>> index(int count) async {
    await library.saveTracks([
      for (var index = 0; index < count; index++)
        buildMetadata('/m/$index.mp3', title: 'T$index'),
    ]);
    return library.watchTracks(const LibrarySort(TrackSortField.title)).first;
  }

  Future<List<Track>> visible() =>
      library.watchTracks(const LibrarySort(TrackSortField.title)).first;

  test('masquer : retiré des listes et des favoris, réaffichable', () async {
    final [a, b] = await index(2);
    await favorites.setFavorite(a.id, isFavorite: true);

    await library.setHidden([a.id], hidden: true);
    expect((await visible()).map((track) => track.id), [b.id]);
    expect(await favorites.watchFavorites().first, isEmpty);
    expect((await library.watchHiddenTracks().first).single.id, a.id);

    await library.setHidden([a.id], hidden: false);
    expect(await visible(), hasLength(2));
    expect(await library.watchHiddenTracks().first, isEmpty);
    expect((await favorites.watchFavorites().first).single.id, a.id);
  });

  test('un morceau masqué n’est pas réintroduit par un rescan', () async {
    final [a, _] = await index(2);
    await library.setHidden([a.id], hidden: true);

    await library.saveTracks([buildMetadata('/m/0.mp3', title: 'Nouveau')]);

    expect(await visible(), hasLength(1));
    expect((await visible()).single.filePath, '/m/1.mp3');
  });

  test('plus de 500 morceaux : masquage et favoris par paquets', () async {
    final tracks = await index(620);
    final ids = [for (final track in tracks) track.id];

    await favorites.setFavorites(ids, isFavorite: true);
    expect(await favorites.watchFavoriteIds().first, ids.toSet());
    await favorites.setFavorites(ids, isFavorite: true);
    expect(await favorites.watchFavoriteIds().first, hasLength(620));

    await library.setHidden(ids.take(610), hidden: true);
    expect(await visible(), hasLength(10));

    await favorites.setFavorites(ids, isFavorite: false);
    expect(await favorites.watchFavoriteIds().first, isEmpty);
  });

  test('erreurs de base : DatabaseFailure', () async {
    final sqliteError = SqliteException(
      extendedResultCode: 13,
      message: 'database or disk is full',
    );
    final libraryDao = _MockLibraryDao();
    final favoritesDao = _MockFavoritesDao();
    when(() => libraryDao.setHidden(any(), hidden: any(named: 'hidden')))
        .thenThrow(sqliteError);
    when(() => favoritesDao.removeAll(any())).thenThrow(sqliteError);

    await expectLater(
      LibraryRepositoryImpl(libraryDao).setHidden([1], hidden: true),
      throwsA(isA<DatabaseFailure>()),
    );
    await expectLater(
      FavoritesRepositoryImpl(favoritesDao)
          .setFavorites([1], isFavorite: false),
      throwsA(isA<DatabaseFailure>()),
    );
  });
}

class _MockLibraryDao extends Mock implements LibraryDao {}

class _MockFavoritesDao extends Mock implements FavoritesDao {}
