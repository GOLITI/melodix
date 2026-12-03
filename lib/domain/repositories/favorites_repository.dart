import 'package:melodix/domain/entities/track.dart';

/// Morceaux favoris.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class FavoritesRepository {
  /// Identifiants des morceaux favoris, réémis à chaque changement.
  Stream<Set<int>> watchFavoriteIds();

  /// Morceaux favoris, du plus récemment ajouté au plus ancien.
  Stream<List<Track>> watchFavorites();

  /// Ajoute ([isFavorite] vrai) ou retire le morceau des favoris. Sans effet
  /// si le morceau est déjà dans l'état demandé.
  Future<void> setFavorite(int trackId, {required bool isFavorite});

  /// [setFavorite] pour plusieurs morceaux, en une seule transaction.
  Future<void> setFavorites(Iterable<int> trackIds, {required bool isFavorite});
}
