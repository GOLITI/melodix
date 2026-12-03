import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/usecases/toggle_favorite.dart';
import 'package:melodix/domain/usecases/track_batch_actions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'favorites_controller.g.dart';

/// Identifiants des favoris : un seul flux pour toute l'application. Chaque
/// cœur lit son morceau via [isFavoriteProvider] et se met à jour dès qu'un
/// favori change, sur tous les écrans visibles.
@Riverpod(keepAlive: true)
Stream<Set<int>> favoriteIds(Ref ref) =>
    ref.watch(favoritesRepositoryProvider).watchFavoriteIds();

/// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
/// l'état change.
@riverpod
bool isFavorite(Ref ref, int trackId) =>
    ref.watch(favoriteIdsProvider).value?.contains(trackId) ?? false;

/// Morceaux favoris, du plus récemment ajouté au plus ancien.
@riverpod
Stream<List<Track>> favoriteTracks(Ref ref) =>
    ref.watch(favoritesRepositoryProvider).watchFavorites();

/// Commandes des favoris. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
@Riverpod(keepAlive: true)
class FavoritesController extends _$FavoritesController {
  @override
  void build() {}

  /// Bascule l'état favori de [trackId] et retourne le nouvel état.
  ///
  /// L'état actuel est relu en base : un provider sans auditeur est mis en
  /// pause par Riverpod et n'émettrait pas.
  Future<bool> toggle(int trackId) async {
    final repository = ref.read(favoritesRepositoryProvider);
    final ids = await repository.watchFavoriteIds().first;
    return ToggleFavorite(repository)(
      trackId,
      isFavorite: ids.contains(trackId),
    );
  }

  /// Favoris d'une sélection : retire si tous sont favoris, ajoute sinon.
  /// Retourne vrai si les morceaux ont été ajoutés.
  Future<bool> toggleAll(List<int> trackIds) async {
    final repository = ref.read(favoritesRepositoryProvider);
    final ids = await repository.watchFavoriteIds().first;
    return ToggleFavorites(repository)(trackIds, favoriteIds: ids);
  }
}
