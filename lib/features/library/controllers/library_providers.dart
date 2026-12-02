import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/album.dart';
import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/usecases/watch_last_scan.dart';
import 'package:melodix/features/library/controllers/library_sort_controllers.dart';
import 'package:melodix/features/library/controllers/track_filter_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_providers.g.dart';

/// Morceaux triés et filtrés selon le tri et les filtres persistés.
@riverpod
Stream<List<Track>> libraryTracks(Ref ref) async* {
  final sort = await ref.watch(trackSortControllerProvider.future);
  final filter = await ref.watch(trackFilterControllerProvider.future);
  yield* ref.watch(libraryRepositoryProvider).watchTracks(sort, filter: filter);
}

/// Albums triés selon le tri persisté.
@riverpod
Stream<List<Album>> libraryAlbums(Ref ref) async* {
  final sort = await ref.watch(albumSortControllerProvider.future);
  yield* ref.watch(libraryRepositoryProvider).watchAlbums(sort);
}

/// Artistes triés selon le tri persisté.
@riverpod
Stream<List<Artist>> libraryArtists(Ref ref) async* {
  final sort = await ref.watch(artistSortControllerProvider.future);
  yield* ref.watch(libraryRepositoryProvider).watchArtists(sort);
}

@riverpod
Stream<LibrarySummary> librarySummary(Ref ref) =>
    ref.watch(libraryRepositoryProvider).watchSummary();

@riverpod
Stream<DateTime?> lastLibraryScan(Ref ref) =>
    WatchLastScan(ref.watch(settingsRepositoryProvider))();

@riverpod
Stream<Album?> albumDetail(Ref ref, int albumId) =>
    ref.watch(libraryRepositoryProvider).watchAlbum(albumId);

@riverpod
Stream<List<Track>> albumTracks(Ref ref, int albumId) =>
    ref.watch(libraryRepositoryProvider).watchAlbumTracks(albumId);

@riverpod
Stream<Artist?> artistDetail(Ref ref, int artistId) =>
    ref.watch(libraryRepositoryProvider).watchArtist(artistId);

@riverpod
Stream<List<Album>> artistAlbums(Ref ref, int artistId) =>
    ref.watch(libraryRepositoryProvider).watchArtistAlbums(artistId);

@riverpod
Stream<List<Track>> artistTracks(Ref ref, int artistId) =>
    ref.watch(libraryRepositoryProvider).watchArtistTracks(artistId);
