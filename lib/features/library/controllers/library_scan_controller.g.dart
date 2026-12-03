// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_scan_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel du scan : un seul scan à la fois, progression en temps réel.

@ProviderFor(LibraryScanController)
final libraryScanControllerProvider = LibraryScanControllerProvider._();

/// ViewModel du scan : un seul scan à la fois, progression en temps réel.
final class LibraryScanControllerProvider
    extends $NotifierProvider<LibraryScanController, LibraryScanState> {
  /// ViewModel du scan : un seul scan à la fois, progression en temps réel.
  LibraryScanControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryScanControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryScanControllerHash();

  @$internal
  @override
  LibraryScanController create() => LibraryScanController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryScanState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryScanState>(value),
    );
  }
}

String _$libraryScanControllerHash() =>
    r'61d3c4a8f53f2da3f199a99434497350791dc242';

/// ViewModel du scan : un seul scan à la fois, progression en temps réel.

abstract class _$LibraryScanController extends $Notifier<LibraryScanState> {
  LibraryScanState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryScanState, LibraryScanState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryScanState, LibraryScanState>,
              LibraryScanState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
