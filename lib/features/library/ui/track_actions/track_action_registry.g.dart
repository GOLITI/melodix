// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_action_registry.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Registre des actions de morceau, triées par [TrackAction.order].
///
/// Pour ajouter des actions, une fonctionnalité expose un provider
/// `List<TrackAction>` et l'ajoute à la liste ci-dessous.

@ProviderFor(trackActions)
final trackActionsProvider = TrackActionsProvider._();

/// Registre des actions de morceau, triées par [TrackAction.order].
///
/// Pour ajouter des actions, une fonctionnalité expose un provider
/// `List<TrackAction>` et l'ajoute à la liste ci-dessous.

final class TrackActionsProvider
    extends
        $FunctionalProvider<
          List<TrackAction>,
          List<TrackAction>,
          List<TrackAction>
        >
    with $Provider<List<TrackAction>> {
  /// Registre des actions de morceau, triées par [TrackAction.order].
  ///
  /// Pour ajouter des actions, une fonctionnalité expose un provider
  /// `List<TrackAction>` et l'ajoute à la liste ci-dessous.
  TrackActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackActionsHash();

  @$internal
  @override
  $ProviderElement<List<TrackAction>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackAction> create(Ref ref) {
    return trackActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackAction>>(value),
    );
  }
}

String _$trackActionsHash() => r'25e36435bfcd6c6767470912d652dbfdc8858daa';
