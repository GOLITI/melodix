// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Playlists utilisateur, par nom.

@ProviderFor(playlists)
final playlistsProvider = PlaylistsProvider._();

/// Playlists utilisateur, par nom.

final class PlaylistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Playlist>>,
          List<Playlist>,
          Stream<List<Playlist>>
        >
    with $FutureModifier<List<Playlist>>, $StreamProvider<List<Playlist>> {
  /// Playlists utilisateur, par nom.
  PlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistsHash();

  @$internal
  @override
  $StreamProviderElement<List<Playlist>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Playlist>> create(Ref ref) {
    return playlists(ref);
  }
}

String _$playlistsHash() => r'da1e361c5aa9eb24f2f5bbb087cb3b2a84011efc';

/// Une playlist (`null` si supprimée).

@ProviderFor(playlistDetail)
final playlistDetailProvider = PlaylistDetailFamily._();

/// Une playlist (`null` si supprimée).

final class PlaylistDetailProvider
    extends
        $FunctionalProvider<AsyncValue<Playlist?>, Playlist?, Stream<Playlist?>>
    with $FutureModifier<Playlist?>, $StreamProvider<Playlist?> {
  /// Une playlist (`null` si supprimée).
  PlaylistDetailProvider._({
    required PlaylistDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'playlistDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistDetailHash();

  @override
  String toString() {
    return r'playlistDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Playlist?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Playlist?> create(Ref ref) {
    final argument = this.argument as int;
    return playlistDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistDetailHash() => r'a17852dba3c585af1957e89d49b1d6b7db705cac';

/// Une playlist (`null` si supprimée).

final class PlaylistDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Playlist?>, int> {
  PlaylistDetailFamily._()
    : super(
        retry: null,
        name: r'playlistDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Une playlist (`null` si supprimée).

  PlaylistDetailProvider call(int playlistId) =>
      PlaylistDetailProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistDetailProvider';
}

/// Entrées d'une playlist, dans l'ordre.

@ProviderFor(playlistEntries)
final playlistEntriesProvider = PlaylistEntriesFamily._();

/// Entrées d'une playlist, dans l'ordre.

final class PlaylistEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlaylistEntry>>,
          List<PlaylistEntry>,
          Stream<List<PlaylistEntry>>
        >
    with
        $FutureModifier<List<PlaylistEntry>>,
        $StreamProvider<List<PlaylistEntry>> {
  /// Entrées d'une playlist, dans l'ordre.
  PlaylistEntriesProvider._({
    required PlaylistEntriesFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'playlistEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistEntriesHash();

  @override
  String toString() {
    return r'playlistEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<PlaylistEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PlaylistEntry>> create(Ref ref) {
    final argument = this.argument as int;
    return playlistEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistEntriesHash() => r'53f285d1145e41177262f8db22ae73d94cb3fe21';

/// Entrées d'une playlist, dans l'ordre.

final class PlaylistEntriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<PlaylistEntry>>, int> {
  PlaylistEntriesFamily._()
    : super(
        retry: null,
        name: r'playlistEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Entrées d'une playlist, dans l'ordre.

  PlaylistEntriesProvider call(int playlistId) =>
      PlaylistEntriesProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistEntriesProvider';
}

/// Playlist système « Récemment ajoutés ».

@ProviderFor(recentlyAdded)
final recentlyAddedProvider = RecentlyAddedProvider._();

/// Playlist système « Récemment ajoutés ».

final class RecentlyAddedProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  /// Playlist système « Récemment ajoutés ».
  RecentlyAddedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentlyAddedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentlyAddedHash();

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    return recentlyAdded(ref);
  }
}

String _$recentlyAddedHash() => r'051779720c763690e9c80e2c3939e0a1cc4fe348';

/// Commandes des playlists. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

@ProviderFor(PlaylistsController)
final playlistsControllerProvider = PlaylistsControllerProvider._();

/// Commandes des playlists. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
final class PlaylistsControllerProvider
    extends $NotifierProvider<PlaylistsController, void> {
  /// Commandes des playlists. Une écriture qui échoue lève sa `Failure` à
  /// l'appelant, qui l'affiche.
  PlaylistsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistsControllerHash();

  @$internal
  @override
  PlaylistsController create() => PlaylistsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$playlistsControllerHash() =>
    r'c340752cc1caf3b05140e702af4701d380411601';

/// Commandes des playlists. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

abstract class _$PlaylistsController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
