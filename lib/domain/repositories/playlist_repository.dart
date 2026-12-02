import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';

/// Playlists utilisateur et playlists système calculées.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class PlaylistRepository {
  /// Playlists par nom.
  Stream<List<Playlist>> watchPlaylists();

  /// Émet `null` si la playlist n'existe pas (ou plus).
  Stream<Playlist?> watchPlaylist(int playlistId);

  /// Entrées de la playlist, dans l'ordre.
  Stream<List<PlaylistEntry>> watchEntries(int playlistId);

  /// Playlist système « Récemment ajoutés » : les [limit] derniers morceaux
  /// indexés, du plus récent au plus ancien.
  Stream<List<Track>> watchRecentlyAdded({int limit});

  /// Crée une playlist vide et retourne son identifiant.
  Future<int> create(String name);

  Future<void> rename(int playlistId, String name);

  Future<void> delete(int playlistId);

  /// Parmi [trackIds], ceux déjà présents dans la playlist.
  Future<Set<int>> presentTrackIds(int playlistId, Iterable<int> trackIds);

  /// Ajoute [trackIds] à la fin, dans l'ordre donné.
  Future<void> addTracks(int playlistId, List<int> trackIds);

  /// Retire l'entrée à [position].
  Future<void> removeEntry(int playlistId, int position);

  /// Applique un nouvel ordre : [positions] liste toutes les positions
  /// actuelles dans l'ordre voulu. Les positions sont renumérotées à partir
  /// de 0.
  Future<void> reorder(int playlistId, List<int> positions);
}
