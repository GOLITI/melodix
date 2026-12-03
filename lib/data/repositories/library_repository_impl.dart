import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/library_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/audio_file.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:melodix/domain/entities/track_metadata.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_repository_impl.g.dart';

/// [LibraryRepository] adossé à la base drift.
final class LibraryRepositoryImpl implements LibraryRepository {
  const LibraryRepositoryImpl(this._dao, {this._clock = DateTime.now});

  final LibraryDao _dao;
  final DateTime Function() _clock;

  static const String _readError = 'Lecture de la bibliothèque impossible';
  static const String _writeError = 'Écriture de la bibliothèque impossible';

  @override
  Stream<List<Track>> watchTracks(
    LibrarySort<TrackSortField> sort, {
    TrackFilter filter = TrackFilter.none,
  }) => guardFailureStream(_readError, _dao.watchTracks(sort, filter: filter));

  @override
  Stream<FilterOptions> watchFilterOptions() =>
      guardFailureStream(_readError, _dao.watchFilterOptions());

  @override
  Stream<List<Album>> watchAlbums(LibrarySort<AlbumSortField> sort) =>
      guardFailureStream(_readError, _dao.watchAlbums(sort));

  @override
  Stream<List<Artist>> watchArtists(LibrarySort<ArtistSortField> sort) =>
      guardFailureStream(_readError, _dao.watchArtists(sort));

  @override
  Stream<Album?> watchAlbum(int albumId) =>
      guardFailureStream(_readError, _dao.watchAlbum(albumId));

  @override
  Stream<List<Track>> watchAlbumTracks(int albumId) =>
      guardFailureStream(_readError, _dao.watchAlbumTracks(albumId));

  @override
  Stream<Artist?> watchArtist(int artistId) =>
      guardFailureStream(_readError, _dao.watchArtist(artistId));

  @override
  Stream<List<Album>> watchArtistAlbums(int artistId) =>
      guardFailureStream(_readError, _dao.watchArtistAlbums(artistId));

  @override
  Stream<List<Track>> watchArtistTracks(int artistId) =>
      guardFailureStream(_readError, _dao.watchArtistTracks(artistId));

  @override
  Stream<LibrarySummary> watchSummary() =>
      guardFailureStream(_readError, _dao.watchSummary());

  @override
  Future<Map<String, IndexedFile>> indexedFiles() =>
      guardFailure(_readError, _dao.indexedFiles);

  @override
  Future<Map<String, List<String>>> logicalKeys() =>
      guardFailure(_readError, _dao.logicalKeys);

  @override
  Future<void> saveTracks(List<TrackMetadata> tracks) =>
      guardFailure(_writeError, () => _dao.saveTracks(tracks, now: _clock()));

  @override
  Future<void> markUnavailable(Iterable<String> filePaths) =>
      guardFailure(_writeError, () => _dao.markUnavailable(filePaths));

  @override
  Future<void> setHidden(Iterable<int> trackIds, {required bool hidden}) =>
      guardFailure(_writeError, () => _dao.setHidden(trackIds, hidden: hidden));

  @override
  Stream<List<Track>> watchHiddenTracks() =>
      guardFailureStream(_readError, _dao.watchHiddenTracks());

  @override
  Future<int> deleteTracks(Iterable<String> filePaths) =>
      guardFailure(_writeError, () => _dao.deleteTracks(filePaths));

  @override
  Future<Set<String>> artworkPaths() =>
      guardFailure(_readError, _dao.artworkPaths);

  @override
  Future<void> clearArtwork(Iterable<String> artworkPaths) =>
      guardFailure(_writeError, () => _dao.clearArtwork(artworkPaths));
}

@Riverpod(keepAlive: true)
LibraryRepository libraryRepository(Ref ref) =>
    LibraryRepositoryImpl(ref.watch(appDatabaseProvider).libraryDao);
