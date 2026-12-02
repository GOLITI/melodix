// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel du lecteur : l'unique état de lecture de l'application, lu par
/// Now Playing, le mini lecteur et les listes, et les commandes associées.

@ProviderFor(PlayerController)
final playerControllerProvider = PlayerControllerProvider._();

/// ViewModel du lecteur : l'unique état de lecture de l'application, lu par
/// Now Playing, le mini lecteur et les listes, et les commandes associées.
final class PlayerControllerProvider
    extends $StreamNotifierProvider<PlayerController, PlaybackInfo> {
  /// ViewModel du lecteur : l'unique état de lecture de l'application, lu par
  /// Now Playing, le mini lecteur et les listes, et les commandes associées.
  PlayerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerControllerHash();

  @$internal
  @override
  PlayerController create() => PlayerController();
}

String _$playerControllerHash() => r'6f419b4800b046ec7bf10e7f7469f999e495b7bf';

/// ViewModel du lecteur : l'unique état de lecture de l'application, lu par
/// Now Playing, le mini lecteur et les listes, et les commandes associées.

abstract class _$PlayerController extends $StreamNotifier<PlaybackInfo> {
  Stream<PlaybackInfo> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PlaybackInfo>, PlaybackInfo>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PlaybackInfo>, PlaybackInfo>,
              AsyncValue<PlaybackInfo>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Position du morceau courant (diffusée à part : elle change en continu).

@ProviderFor(playbackPosition)
final playbackPositionProvider = PlaybackPositionProvider._();

/// Position du morceau courant (diffusée à part : elle change en continu).

final class PlaybackPositionProvider
    extends
        $FunctionalProvider<AsyncValue<Duration>, Duration, Stream<Duration>>
    with $FutureModifier<Duration>, $StreamProvider<Duration> {
  /// Position du morceau courant (diffusée à part : elle change en continu).
  PlaybackPositionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackPositionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackPositionHash();

  @$internal
  @override
  $StreamProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration> create(Ref ref) {
    return playbackPosition(ref);
  }
}

String _$playbackPositionHash() => r'66101870d874b2b5a1f92f257506d0b3fb4b73d8';

/// Morceaux sautés car absents ou illisibles (message à l'utilisateur).

@ProviderFor(skippedTrack)
final skippedTrackProvider = SkippedTrackProvider._();

/// Morceaux sautés car absents ou illisibles (message à l'utilisateur).

final class SkippedTrackProvider
    extends $FunctionalProvider<AsyncValue<Track>, Track, Stream<Track>>
    with $FutureModifier<Track>, $StreamProvider<Track> {
  /// Morceaux sautés car absents ou illisibles (message à l'utilisateur).
  SkippedTrackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'skippedTrackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skippedTrackHash();

  @$internal
  @override
  $StreamProviderElement<Track> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Track> create(Ref ref) {
    return skippedTrack(ref);
  }
}

String _$skippedTrackHash() => r'8e418af7d3af40ec2d7739147c69f5a9117036ea';

/// Vrai pendant la lecture (anime l'indicateur du morceau courant).

@ProviderFor(isPlaying)
final isPlayingProvider = IsPlayingProvider._();

/// Vrai pendant la lecture (anime l'indicateur du morceau courant).

final class IsPlayingProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai pendant la lecture (anime l'indicateur du morceau courant).
  IsPlayingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isPlayingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isPlayingHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isPlaying(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isPlayingHash() => r'b1e9932490cdf7bc6dadd2c942d1893e4b88995d';

/// Identifiant du morceau en cours, pour le mettre en évidence dans les
/// listes. Riverpod ne notifie les listes que si cet identifiant change.

@ProviderFor(currentTrackId)
final currentTrackIdProvider = CurrentTrackIdProvider._();

/// Identifiant du morceau en cours, pour le mettre en évidence dans les
/// listes. Riverpod ne notifie les listes que si cet identifiant change.

final class CurrentTrackIdProvider extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// Identifiant du morceau en cours, pour le mettre en évidence dans les
  /// listes. Riverpod ne notifie les listes que si cet identifiant change.
  CurrentTrackIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentTrackIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentTrackIdHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return currentTrackId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$currentTrackIdHash() => r'bc6816986d9134eee6fdb2abcbf91ff3a025cf35';
