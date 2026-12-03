// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equalizer_port_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Égaliseur unique de l'application : celui d'Android, branché sur le
/// lecteur ; ailleurs (iOS), aucun égaliseur n'est disponible.

@ProviderFor(equalizerPort)
final equalizerPortProvider = EqualizerPortProvider._();

/// Égaliseur unique de l'application : celui d'Android, branché sur le
/// lecteur ; ailleurs (iOS), aucun égaliseur n'est disponible.

final class EqualizerPortProvider
    extends $FunctionalProvider<EqualizerPort, EqualizerPort, EqualizerPort>
    with $Provider<EqualizerPort> {
  /// Égaliseur unique de l'application : celui d'Android, branché sur le
  /// lecteur ; ailleurs (iOS), aucun égaliseur n'est disponible.
  EqualizerPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equalizerPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equalizerPortHash();

  @$internal
  @override
  $ProviderElement<EqualizerPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EqualizerPort create(Ref ref) {
    return equalizerPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EqualizerPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EqualizerPort>(value),
    );
  }
}

String _$equalizerPortHash() => r'82822d431538d016875772fb9fbb4044d8f1269b';
