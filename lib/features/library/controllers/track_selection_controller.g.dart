// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_selection_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sélection multiple de morceaux, dans l'ordre de sélection. Vide : mode
/// normal ; non vide : un appui sur une ligne la sélectionne ou la
/// désélectionne, la barre de sélection remplace le mini lecteur.

@ProviderFor(TrackSelection)
final trackSelectionProvider = TrackSelectionProvider._();

/// Sélection multiple de morceaux, dans l'ordre de sélection. Vide : mode
/// normal ; non vide : un appui sur une ligne la sélectionne ou la
/// désélectionne, la barre de sélection remplace le mini lecteur.
final class TrackSelectionProvider
    extends $NotifierProvider<TrackSelection, List<Track>> {
  /// Sélection multiple de morceaux, dans l'ordre de sélection. Vide : mode
  /// normal ; non vide : un appui sur une ligne la sélectionne ou la
  /// désélectionne, la barre de sélection remplace le mini lecteur.
  TrackSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackSelectionHash();

  @$internal
  @override
  TrackSelection create() => TrackSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Track> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Track>>(value),
    );
  }
}

String _$trackSelectionHash() => r'85ee29c5a5f2fece2b808ade6fd9a9099b3fe194';

/// Sélection multiple de morceaux, dans l'ordre de sélection. Vide : mode
/// normal ; non vide : un appui sur une ligne la sélectionne ou la
/// désélectionne, la barre de sélection remplace le mini lecteur.

abstract class _$TrackSelection extends $Notifier<List<Track>> {
  List<Track> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Track>, List<Track>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Track>, List<Track>>,
              List<Track>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Vrai si le morceau est sélectionné (seules les lignes concernées sont
/// reconstruites).

@ProviderFor(isTrackSelected)
final isTrackSelectedProvider = IsTrackSelectedFamily._();

/// Vrai si le morceau est sélectionné (seules les lignes concernées sont
/// reconstruites).

final class IsTrackSelectedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai si le morceau est sélectionné (seules les lignes concernées sont
  /// reconstruites).
  IsTrackSelectedProvider._({
    required IsTrackSelectedFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'isTrackSelectedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isTrackSelectedHash();

  @override
  String toString() {
    return r'isTrackSelectedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as int;
    return isTrackSelected(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsTrackSelectedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isTrackSelectedHash() => r'0ad3bb2bba17874c0f97afa2d020a3091e6f9388';

/// Vrai si le morceau est sélectionné (seules les lignes concernées sont
/// reconstruites).

final class IsTrackSelectedFamily extends $Family
    with $FunctionalFamilyOverride<bool, int> {
  IsTrackSelectedFamily._()
    : super(
        retry: null,
        name: r'isTrackSelectedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Vrai si le morceau est sélectionné (seules les lignes concernées sont
  /// reconstruites).

  IsTrackSelectedProvider call(int trackId) =>
      IsTrackSelectedProvider._(argument: trackId, from: this);

  @override
  String toString() => r'isTrackSelectedProvider';
}

/// Vrai pendant la sélection multiple.

@ProviderFor(isSelecting)
final isSelectingProvider = IsSelectingProvider._();

/// Vrai pendant la sélection multiple.

final class IsSelectingProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai pendant la sélection multiple.
  IsSelectingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isSelectingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isSelectingHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isSelecting(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isSelectingHash() => r'780ba2af05c91e0ac50c13d8c2701985040928ed';
