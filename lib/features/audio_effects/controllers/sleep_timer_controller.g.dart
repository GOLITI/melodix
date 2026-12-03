// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sleep_timer_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel du minuteur de sommeil. Le minuteur lui-même vit dans le
/// lecteur (`MelodixAudioHandler`) : il continue en arrière-plan.

@ProviderFor(SleepTimerController)
final sleepTimerControllerProvider = SleepTimerControllerProvider._();

/// ViewModel du minuteur de sommeil. Le minuteur lui-même vit dans le
/// lecteur (`MelodixAudioHandler`) : il continue en arrière-plan.
final class SleepTimerControllerProvider
    extends $StreamNotifierProvider<SleepTimerController, SleepTimerStatus> {
  /// ViewModel du minuteur de sommeil. Le minuteur lui-même vit dans le
  /// lecteur (`MelodixAudioHandler`) : il continue en arrière-plan.
  SleepTimerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sleepTimerControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sleepTimerControllerHash();

  @$internal
  @override
  SleepTimerController create() => SleepTimerController();
}

String _$sleepTimerControllerHash() =>
    r'30f1a72e6a3e074a00608dacadaae0ec01f8aeaa';

/// ViewModel du minuteur de sommeil. Le minuteur lui-même vit dans le
/// lecteur (`MelodixAudioHandler`) : il continue en arrière-plan.

abstract class _$SleepTimerController
    extends $StreamNotifier<SleepTimerStatus> {
  Stream<SleepTimerStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<SleepTimerStatus>, SleepTimerStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SleepTimerStatus>, SleepTimerStatus>,
              AsyncValue<SleepTimerStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
