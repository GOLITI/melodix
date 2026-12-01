import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/usecases/library_sort_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_sort_controllers.g.dart';

/// Tri par défaut de chaque onglet.
abstract final class DefaultSorts {
  static const LibrarySort<TrackSortField> tracks = LibrarySort(
    TrackSortField.title,
  );
  static const LibrarySort<AlbumSortField> albums = LibrarySort(
    AlbumSortField.title,
  );
  static const LibrarySort<ArtistSortField> artists = LibrarySort(
    ArtistSortField.name,
  );
}

/// ViewModel du tri des morceaux (persisté).
@Riverpod(keepAlive: true)
class TrackSortController extends _$TrackSortController {
  LibrarySortPreference<TrackSortField> get _preference =>
      LibrarySortPreference(
        settings: ref.read(settingsRepositoryProvider),
        key: SettingKeys.trackSort,
        fields: TrackSortField.values,
        fallback: DefaultSorts.tracks,
      );

  @override
  Stream<LibrarySort<TrackSortField>> build() {
    ref.watch(settingsRepositoryProvider);
    return _preference.watch();
  }

  Future<void> select(LibrarySort<TrackSortField> sort) async {
    try {
      await _preference.save(sort);
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}

/// ViewModel du tri des albums (persisté).
@Riverpod(keepAlive: true)
class AlbumSortController extends _$AlbumSortController {
  LibrarySortPreference<AlbumSortField> get _preference =>
      LibrarySortPreference(
        settings: ref.read(settingsRepositoryProvider),
        key: SettingKeys.albumSort,
        fields: AlbumSortField.values,
        fallback: DefaultSorts.albums,
      );

  @override
  Stream<LibrarySort<AlbumSortField>> build() {
    ref.watch(settingsRepositoryProvider);
    return _preference.watch();
  }

  Future<void> select(LibrarySort<AlbumSortField> sort) async {
    try {
      await _preference.save(sort);
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}

/// ViewModel du tri des artistes (persisté).
@Riverpod(keepAlive: true)
class ArtistSortController extends _$ArtistSortController {
  LibrarySortPreference<ArtistSortField> get _preference =>
      LibrarySortPreference(
        settings: ref.read(settingsRepositoryProvider),
        key: SettingKeys.artistSort,
        fields: ArtistSortField.values,
        fallback: DefaultSorts.artists,
      );

  @override
  Stream<LibrarySort<ArtistSortField>> build() {
    ref.watch(settingsRepositoryProvider);
    return _preference.watch();
  }

  Future<void> select(LibrarySort<ArtistSortField> sort) async {
    try {
      await _preference.save(sort);
    } on Failure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
    }
  }
}
