// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Morceaux triés selon le tri persisté.

@ProviderFor(libraryTracks)
final libraryTracksProvider = LibraryTracksProvider._();

/// Morceaux triés selon le tri persisté.

final class LibraryTracksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  /// Morceaux triés selon le tri persisté.
  LibraryTracksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryTracksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryTracksHash();

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    return libraryTracks(ref);
  }
}

String _$libraryTracksHash() => r'0a25545f5e527450cc54cfc555b68f8d4c690d90';

/// Albums triés selon le tri persisté.

@ProviderFor(libraryAlbums)
final libraryAlbumsProvider = LibraryAlbumsProvider._();

/// Albums triés selon le tri persisté.

final class LibraryAlbumsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Album>>,
          List<Album>,
          Stream<List<Album>>
        >
    with $FutureModifier<List<Album>>, $StreamProvider<List<Album>> {
  /// Albums triés selon le tri persisté.
  LibraryAlbumsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryAlbumsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryAlbumsHash();

  @$internal
  @override
  $StreamProviderElement<List<Album>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Album>> create(Ref ref) {
    return libraryAlbums(ref);
  }
}

String _$libraryAlbumsHash() => r'ed744da1636d048c46c3bb65aa7ab596de33f080';

/// Artistes triés selon le tri persisté.

@ProviderFor(libraryArtists)
final libraryArtistsProvider = LibraryArtistsProvider._();

/// Artistes triés selon le tri persisté.

final class LibraryArtistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Artist>>,
          List<Artist>,
          Stream<List<Artist>>
        >
    with $FutureModifier<List<Artist>>, $StreamProvider<List<Artist>> {
  /// Artistes triés selon le tri persisté.
  LibraryArtistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryArtistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryArtistsHash();

  @$internal
  @override
  $StreamProviderElement<List<Artist>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Artist>> create(Ref ref) {
    return libraryArtists(ref);
  }
}

String _$libraryArtistsHash() => r'3d562a46799cc242d225a46661214ecc4541db3a';

@ProviderFor(librarySummary)
final librarySummaryProvider = LibrarySummaryProvider._();

final class LibrarySummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibrarySummary>,
          LibrarySummary,
          Stream<LibrarySummary>
        >
    with $FutureModifier<LibrarySummary>, $StreamProvider<LibrarySummary> {
  LibrarySummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'librarySummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$librarySummaryHash();

  @$internal
  @override
  $StreamProviderElement<LibrarySummary> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LibrarySummary> create(Ref ref) {
    return librarySummary(ref);
  }
}

String _$librarySummaryHash() => r'5646f4bcaf02a46a6a2cb720f4084d7c149b1d96';

@ProviderFor(libraryDuplicates)
final libraryDuplicatesProvider = LibraryDuplicatesProvider._();

final class LibraryDuplicatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DuplicateGroup>>,
          List<DuplicateGroup>,
          Stream<List<DuplicateGroup>>
        >
    with
        $FutureModifier<List<DuplicateGroup>>,
        $StreamProvider<List<DuplicateGroup>> {
  LibraryDuplicatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryDuplicatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryDuplicatesHash();

  @$internal
  @override
  $StreamProviderElement<List<DuplicateGroup>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DuplicateGroup>> create(Ref ref) {
    return libraryDuplicates(ref);
  }
}

String _$libraryDuplicatesHash() => r'e14f64b85773f014f93303bf94b68606ba9b4644';

@ProviderFor(lastLibraryScan)
final lastLibraryScanProvider = LastLibraryScanProvider._();

final class LastLibraryScanProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime?>, DateTime?, Stream<DateTime?>>
    with $FutureModifier<DateTime?>, $StreamProvider<DateTime?> {
  LastLibraryScanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastLibraryScanProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastLibraryScanHash();

  @$internal
  @override
  $StreamProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime?> create(Ref ref) {
    return lastLibraryScan(ref);
  }
}

String _$lastLibraryScanHash() => r'6fceb34e36a8e03a4b2400ec4ad96c7ccdbca1ad';

@ProviderFor(albumDetail)
final albumDetailProvider = AlbumDetailFamily._();

final class AlbumDetailProvider
    extends $FunctionalProvider<AsyncValue<Album?>, Album?, Stream<Album?>>
    with $FutureModifier<Album?>, $StreamProvider<Album?> {
  AlbumDetailProvider._({
    required AlbumDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'albumDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$albumDetailHash();

  @override
  String toString() {
    return r'albumDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Album?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Album?> create(Ref ref) {
    final argument = this.argument as int;
    return albumDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AlbumDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$albumDetailHash() => r'72f6ba69690d346c6ee15fc403792c248ea4844a';

final class AlbumDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Album?>, int> {
  AlbumDetailFamily._()
    : super(
        retry: null,
        name: r'albumDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AlbumDetailProvider call(int albumId) =>
      AlbumDetailProvider._(argument: albumId, from: this);

  @override
  String toString() => r'albumDetailProvider';
}

@ProviderFor(albumTracks)
final albumTracksProvider = AlbumTracksFamily._();

final class AlbumTracksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  AlbumTracksProvider._({
    required AlbumTracksFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'albumTracksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$albumTracksHash();

  @override
  String toString() {
    return r'albumTracksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    final argument = this.argument as int;
    return albumTracks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AlbumTracksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$albumTracksHash() => r'473bd5a2460625e4df714c6961b3b48860e30e14';

final class AlbumTracksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Track>>, int> {
  AlbumTracksFamily._()
    : super(
        retry: null,
        name: r'albumTracksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AlbumTracksProvider call(int albumId) =>
      AlbumTracksProvider._(argument: albumId, from: this);

  @override
  String toString() => r'albumTracksProvider';
}

@ProviderFor(artistDetail)
final artistDetailProvider = ArtistDetailFamily._();

final class ArtistDetailProvider
    extends $FunctionalProvider<AsyncValue<Artist?>, Artist?, Stream<Artist?>>
    with $FutureModifier<Artist?>, $StreamProvider<Artist?> {
  ArtistDetailProvider._({
    required ArtistDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'artistDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$artistDetailHash();

  @override
  String toString() {
    return r'artistDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Artist?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Artist?> create(Ref ref) {
    final argument = this.argument as int;
    return artistDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ArtistDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$artistDetailHash() => r'2cd6b2c361cc0a1661e47f5c4a1e0a9ecade81a9';

final class ArtistDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Artist?>, int> {
  ArtistDetailFamily._()
    : super(
        retry: null,
        name: r'artistDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ArtistDetailProvider call(int artistId) =>
      ArtistDetailProvider._(argument: artistId, from: this);

  @override
  String toString() => r'artistDetailProvider';
}

@ProviderFor(artistAlbums)
final artistAlbumsProvider = ArtistAlbumsFamily._();

final class ArtistAlbumsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Album>>,
          List<Album>,
          Stream<List<Album>>
        >
    with $FutureModifier<List<Album>>, $StreamProvider<List<Album>> {
  ArtistAlbumsProvider._({
    required ArtistAlbumsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'artistAlbumsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$artistAlbumsHash();

  @override
  String toString() {
    return r'artistAlbumsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Album>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Album>> create(Ref ref) {
    final argument = this.argument as int;
    return artistAlbums(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ArtistAlbumsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$artistAlbumsHash() => r'eaf316c1cdbdb63aea97e93236188c87bd64a5ad';

final class ArtistAlbumsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Album>>, int> {
  ArtistAlbumsFamily._()
    : super(
        retry: null,
        name: r'artistAlbumsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ArtistAlbumsProvider call(int artistId) =>
      ArtistAlbumsProvider._(argument: artistId, from: this);

  @override
  String toString() => r'artistAlbumsProvider';
}

@ProviderFor(artistTracks)
final artistTracksProvider = ArtistTracksFamily._();

final class ArtistTracksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  ArtistTracksProvider._({
    required ArtistTracksFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'artistTracksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$artistTracksHash();

  @override
  String toString() {
    return r'artistTracksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    final argument = this.argument as int;
    return artistTracks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ArtistTracksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$artistTracksHash() => r'57c4cafff7adb6a8536b0fe4a8451fc50e8b0eef';

final class ArtistTracksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Track>>, int> {
  ArtistTracksFamily._()
    : super(
        retry: null,
        name: r'artistTracksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ArtistTracksProvider call(int artistId) =>
      ArtistTracksProvider._(argument: artistId, from: this);

  @override
  String toString() => r'artistTracksProvider';
}
