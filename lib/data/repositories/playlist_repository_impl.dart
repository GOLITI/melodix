import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/playlist_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/repositories/playlist_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playlist_repository_impl.g.dart';

/// [PlaylistRepository] adossé à la base drift.
final class PlaylistRepositoryImpl implements PlaylistRepository {
  const PlaylistRepositoryImpl(this._dao, {this._clock = DateTime.now});

  /// Taille de la playlist « Récemment ajoutés ».
  static const int recentlyAddedLimit = 50;

  final PlaylistDao _dao;
  final DateTime Function() _clock;

  static const String _readError = 'Lecture des playlists impossible';
  static const String _writeError = 'Écriture des playlists impossible';

  @override
  Stream<List<Playlist>> watchPlaylists() =>
      guardFailureStream(_readError, _dao.watchPlaylists());

  @override
  Stream<Playlist?> watchPlaylist(int playlistId) =>
      guardFailureStream(_readError, _dao.watchPlaylist(playlistId));

  @override
  Stream<List<PlaylistEntry>> watchEntries(int playlistId) =>
      guardFailureStream(_readError, _dao.watchEntries(playlistId));

  @override
  Stream<List<Track>> watchRecentlyAdded({int limit = recentlyAddedLimit}) =>
      guardFailureStream(_readError, _dao.watchRecentlyAdded(limit));

  @override
  Future<int> create(String name) =>
      guardFailure(_writeError, () => _dao.create(name, _clock()));

  @override
  Future<void> rename(int playlistId, String name) =>
      guardFailure(_writeError, () => _dao.rename(playlistId, name, _clock()));

  @override
  Future<void> delete(int playlistId) =>
      guardFailure(_writeError, () => _dao.deletePlaylist(playlistId));

  @override
  Future<Set<int>> presentTrackIds(int playlistId, Iterable<int> trackIds) =>
      guardFailure(
        _readError,
        () => _dao.presentTrackIds(playlistId, trackIds),
      );

  @override
  Future<void> addTracks(int playlistId, List<int> trackIds) => guardFailure(
    _writeError,
    () => _dao.addTracks(playlistId, trackIds, _clock()),
  );

  @override
  Future<void> removeEntry(int playlistId, int position) => guardFailure(
    _writeError,
    () => _dao.removeEntry(playlistId, position, _clock()),
  );

  @override
  Future<void> reorder(int playlistId, List<int> positions) => guardFailure(
    _writeError,
    () => _dao.reorder(playlistId, positions, _clock()),
  );
}

@Riverpod(keepAlive: true)
PlaylistRepository playlistRepository(Ref ref) =>
    PlaylistRepositoryImpl(ref.watch(appDatabaseProvider).playlistDao);
