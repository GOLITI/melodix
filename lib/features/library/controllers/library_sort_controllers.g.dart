// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_sort_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel du tri des morceaux (persisté).

@ProviderFor(TrackSortController)
final trackSortControllerProvider = TrackSortControllerProvider._();

/// ViewModel du tri des morceaux (persisté).
final class TrackSortControllerProvider
    extends
        $StreamNotifierProvider<
          TrackSortController,
          LibrarySort<TrackSortField>
        > {
  /// ViewModel du tri des morceaux (persisté).
  TrackSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackSortControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackSortControllerHash();

  @$internal
  @override
  TrackSortController create() => TrackSortController();
}

String _$trackSortControllerHash() =>
    r'0959bf73d9f83424d3e09ff9ae8389748801cbb9';

/// ViewModel du tri des morceaux (persisté).

abstract class _$TrackSortController
    extends $StreamNotifier<LibrarySort<TrackSortField>> {
  Stream<LibrarySort<TrackSortField>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<LibrarySort<TrackSortField>>,
              LibrarySort<TrackSortField>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<LibrarySort<TrackSortField>>,
                LibrarySort<TrackSortField>
              >,
              AsyncValue<LibrarySort<TrackSortField>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ViewModel du tri des albums (persisté).

@ProviderFor(AlbumSortController)
final albumSortControllerProvider = AlbumSortControllerProvider._();

/// ViewModel du tri des albums (persisté).
final class AlbumSortControllerProvider
    extends
        $StreamNotifierProvider<
          AlbumSortController,
          LibrarySort<AlbumSortField>
        > {
  /// ViewModel du tri des albums (persisté).
  AlbumSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'albumSortControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$albumSortControllerHash();

  @$internal
  @override
  AlbumSortController create() => AlbumSortController();
}

String _$albumSortControllerHash() =>
    r'4b43ccca22f06d5b8e573e8f6d02463fc6eca3e4';

/// ViewModel du tri des albums (persisté).

abstract class _$AlbumSortController
    extends $StreamNotifier<LibrarySort<AlbumSortField>> {
  Stream<LibrarySort<AlbumSortField>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<LibrarySort<AlbumSortField>>,
              LibrarySort<AlbumSortField>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<LibrarySort<AlbumSortField>>,
                LibrarySort<AlbumSortField>
              >,
              AsyncValue<LibrarySort<AlbumSortField>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// ViewModel du tri des artistes (persisté).

@ProviderFor(ArtistSortController)
final artistSortControllerProvider = ArtistSortControllerProvider._();

/// ViewModel du tri des artistes (persisté).
final class ArtistSortControllerProvider
    extends
        $StreamNotifierProvider<
          ArtistSortController,
          LibrarySort<ArtistSortField>
        > {
  /// ViewModel du tri des artistes (persisté).
  ArtistSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artistSortControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artistSortControllerHash();

  @$internal
  @override
  ArtistSortController create() => ArtistSortController();
}

String _$artistSortControllerHash() =>
    r'1f7bd44a4fb15e3ee050ac3c25493dfa4c97f2b7';

/// ViewModel du tri des artistes (persisté).

abstract class _$ArtistSortController
    extends $StreamNotifier<LibrarySort<ArtistSortField>> {
  Stream<LibrarySort<ArtistSortField>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<LibrarySort<ArtistSortField>>,
              LibrarySort<ArtistSortField>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<LibrarySort<ArtistSortField>>,
                LibrarySort<ArtistSortField>
              >,
              AsyncValue<LibrarySort<ArtistSortField>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
