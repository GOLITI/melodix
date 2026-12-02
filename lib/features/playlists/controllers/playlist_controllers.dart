import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/usecases/playlist_usecases.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playlist_controllers.g.dart';

/// Playlists utilisateur, par nom.
@riverpod
Stream<List<Playlist>> playlists(Ref ref) =>
    ref.watch(playlistRepositoryProvider).watchPlaylists();

/// Une playlist (`null` si supprimée).
@riverpod
Stream<Playlist?> playlistDetail(Ref ref, int playlistId) =>
    ref.watch(playlistRepositoryProvider).watchPlaylist(playlistId);

/// Entrées d'une playlist, dans l'ordre.
@riverpod
Stream<List<PlaylistEntry>> playlistEntries(Ref ref, int playlistId) =>
    ref.watch(playlistRepositoryProvider).watchEntries(playlistId);

/// Playlist système « Récemment ajoutés ».
@riverpod
Stream<List<Track>> recentlyAdded(Ref ref) =>
    ref.watch(playlistRepositoryProvider).watchRecentlyAdded();

/// Commandes des playlists. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
@Riverpod(keepAlive: true)
class PlaylistsController extends _$PlaylistsController {
  @override
  void build() {}

  /// Crée une playlist ; retourne son identifiant.
  Future<int> create(String name) =>
      CreatePlaylist(ref.read(playlistRepositoryProvider))(name);

  Future<void> rename(int playlistId, String name) =>
      RenamePlaylist(ref.read(playlistRepositoryProvider))(playlistId, name);

  Future<void> delete(int playlistId) =>
      ref.read(playlistRepositoryProvider).delete(playlistId);

  Future<AddTracksResult> addTracks(
    int playlistId,
    List<int> trackIds, {
    DuplicatePolicy policy = DuplicatePolicy.ask,
  }) => AddTracksToPlaylist(ref.read(playlistRepositoryProvider))(
    playlistId,
    trackIds,
    policy: policy,
  );

  Future<void> removeEntry(int playlistId, int position) =>
      ref.read(playlistRepositoryProvider).removeEntry(playlistId, position);

  Future<void> reorder(
    int playlistId,
    List<PlaylistEntry> entries,
    int from,
    int to,
  ) => ReorderPlaylist(ref.read(playlistRepositoryProvider))(
    playlistId,
    entries,
    from,
    to,
  );
}
