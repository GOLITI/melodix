import 'package:melodix/domain/repositories/favorites_repository.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/services/file_deletion_port.dart';

/// Favoris d'une sélection : si tous les morceaux sont déjà favoris, ils
/// en sont retirés ; sinon, ils y sont tous ajoutés.
final class ToggleFavorites {
  const ToggleFavorites(this._favorites);

  final FavoritesRepository _favorites;

  /// [favoriteIds] : favoris actuels. Retourne vrai si les morceaux ont été
  /// ajoutés, faux s'ils ont été retirés.
  Future<bool> call(List<int> trackIds, {required Set<int> favoriteIds}) async {
    final add = !trackIds.every(favoriteIds.contains);
    await _favorites.setFavorites(trackIds, isFavorite: add);
    return add;
  }
}

/// Supprime définitivement des fichiers audio, puis les morceaux de la
/// base (playlists, favoris et historique suivent par cascade).
final class DeleteTracks {
  const DeleteTracks(this._files, this._library);

  final FileDeletionPort _files;
  final LibraryRepository _library;

  /// Retourne faux si la suppression a été refusée (rien n'est modifié).
  Future<bool> call(List<String> filePaths) async {
    if (filePaths.isEmpty || !await _files.deleteFiles(filePaths)) {
      return false;
    }
    await _library.deleteTracks(filePaths);
    return true;
  }
}

/// Masque des morceaux de la bibliothèque (le fichier n'est pas touché).
final class HideTracks {
  const HideTracks(this._library);

  final LibraryRepository _library;

  Future<void> call(List<int> trackIds) =>
      _library.setHidden(trackIds, hidden: true);

  /// Annule le masquage.
  Future<void> undo(List<int> trackIds) =>
      _library.setHidden(trackIds, hidden: false);
}
