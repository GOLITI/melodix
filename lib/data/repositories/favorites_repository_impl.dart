import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/favorites_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/favorites_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'favorites_repository_impl.g.dart';

/// [FavoritesRepository] adossé à la base drift.
final class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._dao, {this._clock = DateTime.now});

  final FavoritesDao _dao;
  final DateTime Function() _clock;

  static const String _readError = 'Lecture des favoris impossible';
  static const String _writeError = 'Écriture des favoris impossible';

  @override
  Stream<Set<int>> watchFavoriteIds() =>
      guardFailureStream(_readError, _dao.watchFavoriteIds());

  @override
  Stream<List<Track>> watchFavorites() =>
      guardFailureStream(_readError, _dao.watchFavorites());

  @override
  Future<void> setFavorite(int trackId, {required bool isFavorite}) =>
      guardFailure(
        _writeError,
        () => isFavorite ? _dao.add(trackId, _clock()) : _dao.remove(trackId),
      );

  @override
  Future<void> setFavorites(
    Iterable<int> trackIds, {
    required bool isFavorite,
  }) => guardFailure(
    _writeError,
    () =>
        isFavorite ? _dao.addAll(trackIds, _clock()) : _dao.removeAll(trackIds),
  );
}

@Riverpod(keepAlive: true)
FavoritesRepository favoritesRepository(Ref ref) =>
    FavoritesRepositoryImpl(ref.watch(appDatabaseProvider).favoritesDao);
