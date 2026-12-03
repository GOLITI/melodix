// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equalizer_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(equalizerPreferences)
final equalizerPreferencesProvider = EqualizerPreferencesProvider._();

final class EqualizerPreferencesProvider
    extends
        $FunctionalProvider<
          EqualizerPreferences,
          EqualizerPreferences,
          EqualizerPreferences
        >
    with $Provider<EqualizerPreferences> {
  EqualizerPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equalizerPreferencesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equalizerPreferencesHash();

  @$internal
  @override
  $ProviderElement<EqualizerPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EqualizerPreferences create(Ref ref) {
    return equalizerPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EqualizerPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EqualizerPreferences>(value),
    );
  }
}

String _$equalizerPreferencesHash() =>
    r'54f110f3bbe43edf5c9271632b00d4c138081929';

/// ViewModel de l'égaliseur : activation, profils, réglage par bande.
/// Chaque changement est appliqué à l'appareil puis enregistré.
///
/// Les commandes lèvent une `Failure` si l'appareil ou l'enregistrement
/// échoue.

@ProviderFor(EqualizerController)
final equalizerControllerProvider = EqualizerControllerProvider._();

/// ViewModel de l'égaliseur : activation, profils, réglage par bande.
/// Chaque changement est appliqué à l'appareil puis enregistré.
///
/// Les commandes lèvent une `Failure` si l'appareil ou l'enregistrement
/// échoue.
final class EqualizerControllerProvider
    extends $AsyncNotifierProvider<EqualizerController, EqualizerState> {
  /// ViewModel de l'égaliseur : activation, profils, réglage par bande.
  /// Chaque changement est appliqué à l'appareil puis enregistré.
  ///
  /// Les commandes lèvent une `Failure` si l'appareil ou l'enregistrement
  /// échoue.
  EqualizerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equalizerControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equalizerControllerHash();

  @$internal
  @override
  EqualizerController create() => EqualizerController();
}

String _$equalizerControllerHash() =>
    r'b86db6b2c4f5ff59d6e957ee8bec9f5caf155bfe';

/// ViewModel de l'égaliseur : activation, profils, réglage par bande.
/// Chaque changement est appliqué à l'appareil puis enregistré.
///
/// Les commandes lèvent une `Failure` si l'appareil ou l'enregistrement
/// échoue.

abstract class _$EqualizerController extends $AsyncNotifier<EqualizerState> {
  FutureOr<EqualizerState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<EqualizerState>, EqualizerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<EqualizerState>, EqualizerState>,
              AsyncValue<EqualizerState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
