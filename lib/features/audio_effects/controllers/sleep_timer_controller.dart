import 'package:melodix/data/audio/audio_handler_provider.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sleep_timer_controller.g.dart';

/// ViewModel du minuteur de sommeil. Le minuteur lui-même vit dans le
/// lecteur (`MelodixAudioHandler`) : il continue en arrière-plan.
@Riverpod(keepAlive: true)
class SleepTimerController extends _$SleepTimerController {
  @override
  Stream<SleepTimerStatus> build() async* {
    final handler = await ref.watch(audioHandlerProvider.future);
    yield* handler.sleepTimerStream;
  }

  Future<MelodixAudioHandler> get _handler =>
      ref.read(audioHandlerProvider.future);

  /// Pause de la lecture dans [duration].
  Future<void> start(Duration duration) async =>
      (await _handler).startSleepTimer(duration);

  /// Pause de la lecture à la fin du morceau en cours.
  Future<void> startAtEndOfTrack() async =>
      (await _handler).startSleepTimerAtEndOfTrack();

  Future<void> cancel() async => (await _handler).cancelSleepTimer();
}
