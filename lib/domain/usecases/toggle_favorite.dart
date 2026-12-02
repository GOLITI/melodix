import 'package:melodix/domain/repositories/favorites_repository.dart';

/// Ajoute un morceau aux favoris, ou l'en retire s'il y est déjà.
final class ToggleFavorite {
  const ToggleFavorite(this._favorites);

  final FavoritesRepository _favorites;

  /// [isFavorite] : état actuel du morceau. Retourne le nouvel état.
  Future<bool> call(int trackId, {required bool isFavorite}) async {
    final next = !isFavorite;
    await _favorites.setFavorite(trackId, isFavorite: next);
    return next;
  }
}
