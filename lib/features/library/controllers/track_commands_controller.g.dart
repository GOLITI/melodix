// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_commands_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Morceaux masqués (écran « Morceaux masqués »).

@ProviderFor(hiddenTracks)
final hiddenTracksProvider = HiddenTracksProvider._();

/// Morceaux masqués (écran « Morceaux masqués »).

final class HiddenTracksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  /// Morceaux masqués (écran « Morceaux masqués »).
  HiddenTracksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hiddenTracksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hiddenTracksHash();

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    return hiddenTracks(ref);
  }
}

String _$hiddenTracksHash() => r'ab4cad7d220f7219fbee0a63ff7c9ceebf45a75d';

/// Masquage, partage et suppression de morceaux. Une opération qui échoue lève sa
/// `Failure` à l'appelant, qui l'affiche.

@ProviderFor(TrackCommands)
final trackCommandsProvider = TrackCommandsProvider._();

/// Masquage, partage et suppression de morceaux. Une opération qui échoue lève sa
/// `Failure` à l'appelant, qui l'affiche.
final class TrackCommandsProvider
    extends $NotifierProvider<TrackCommands, void> {
  /// Masquage, partage et suppression de morceaux. Une opération qui échoue lève sa
  /// `Failure` à l'appelant, qui l'affiche.
  TrackCommandsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackCommandsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackCommandsHash();

  @$internal
  @override
  TrackCommands create() => TrackCommands();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$trackCommandsHash() => r'2c4b1cf0e155b2e2b0bff1cca01d3cac537c7057';

/// Masquage, partage et suppression de morceaux. Une opération qui échoue lève sa
/// `Failure` à l'appelant, qui l'affiche.

abstract class _$TrackCommands extends $Notifier<void> {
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
