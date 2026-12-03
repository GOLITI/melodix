import 'package:drift/drift.dart';

import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/tables/albums.dart';
import 'package:melodix/data/database/tables/artists.dart';
import 'package:melodix/data/database/tables/favorites.dart';
import 'package:melodix/data/database/tables/tracks.dart';
import 'package:melodix/data/mappers/library_mappers.dart';
import 'package:melodix/domain/entities/track.dart';

part 'favorites_dao.g.dart';

/// Morceaux favoris (`favorites`). Un morceau supprimé de la bibliothèque
/// disparaît des favoris (cascade) ; un rescan conserve l'identifiant des
/// morceaux, donc leurs favoris.
@DriftAccessor(tables: [Favorites, Tracks, Artists, Albums])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.attachedDatabase);

  Stream<Set<int>> watchFavoriteIds() =>
      (selectOnly(favorites)..addColumns([favorites.trackId]))
          .map((row) => row.read(favorites.trackId)!)
          .watch()
          .map(Set.of);

  /// Du plus récemment ajouté au plus ancien (morceaux masqués exclus).
  Stream<List<Track>> watchFavorites() =>
      (select(favorites).join([
              innerJoin(tracks, tracks.id.equalsExp(favorites.trackId)),
              innerJoin(artists, artists.id.equalsExp(tracks.artistId)),
              innerJoin(albums, albums.id.equalsExp(tracks.albumId)),
            ])
            ..where(tracks.isHidden.equals(false))
            ..orderBy([
              OrderingTerm.desc(favorites.addedAt),
              OrderingTerm.asc(tracks.titleNormalized),
            ]))
          .map(
            (row) => LibraryMappers.track(
              row.readTable(tracks),
              row.readTable(artists),
              row.readTable(albums),
            ),
          )
          .watch();

  /// Idempotent : un morceau déjà favori garde sa date d'ajout.
  Future<void> add(int trackId, DateTime addedAt) => into(favorites).insert(
    FavoritesCompanion.insert(trackId: Value(trackId), addedAt: addedAt),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> remove(int trackId) =>
      (delete(favorites)..where((row) => row.trackId.equals(trackId))).go();

  /// [add] pour plusieurs morceaux, en une transaction.
  Future<void> addAll(Iterable<int> trackIds, DateTime addedAt) => batch((
    batch,
  ) {
    batch.insertAll(favorites, [
      for (final trackId in trackIds.toSet())
        FavoritesCompanion.insert(trackId: Value(trackId), addedAt: addedAt),
    ], mode: InsertMode.insertOrIgnore);
  });

  /// [remove] pour plusieurs morceaux, par paquets, en une transaction.
  Future<void> removeAll(Iterable<int> trackIds) => transaction(() async {
    final ids = trackIds.toSet().toList();
    for (var start = 0; start < ids.length; start += _chunkSize) {
      final chunk = ids.sublist(
        start,
        (start + _chunkSize).clamp(0, ids.length),
      );
      await (delete(favorites)..where((row) => row.trackId.isIn(chunk))).go();
    }
  });

  /// Nombre maximal de valeurs par clause `IN`.
  static const int _chunkSize = 500;
}
