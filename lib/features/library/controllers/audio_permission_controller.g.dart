// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_permission_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel de l'accès aux fichiers audio.

@ProviderFor(AudioPermissionController)
final audioPermissionControllerProvider = AudioPermissionControllerProvider._();

/// ViewModel de l'accès aux fichiers audio.
final class AudioPermissionControllerProvider
    extends
        $AsyncNotifierProvider<
          AudioPermissionController,
          AudioPermissionStatus
        > {
  /// ViewModel de l'accès aux fichiers audio.
  AudioPermissionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioPermissionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioPermissionControllerHash();

  @$internal
  @override
  AudioPermissionController create() => AudioPermissionController();
}

String _$audioPermissionControllerHash() =>
    r'ee91534615516eca175e3bfcf4cb82253ba8cde1';

/// ViewModel de l'accès aux fichiers audio.

abstract class _$AudioPermissionController
    extends $AsyncNotifier<AudioPermissionStatus> {
  FutureOr<AudioPermissionStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<AudioPermissionStatus>, AudioPermissionStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<AudioPermissionStatus>,
                AudioPermissionStatus
              >,
              AsyncValue<AudioPermissionStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
