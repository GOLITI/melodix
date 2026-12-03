// Sous fakeAsync, les commandes se terminent par flushMicrotasks ou elapse :
// leurs Futures ne sont pas attendus.
// ignore_for_file: discarded_futures

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/domain/services/queue_manager.dart';

import '../../helpers/history_fakes.dart';
import '../../helpers/library_fakes.dart';
import '../../helpers/playback_fakes.dart';

/// Minuteur de sommeil du lecteur, sur une horloge simulée.
void main() {
  final tracks = [
    for (var id = 1; id <= 3; id++)
      buildTrack(id: id, title: 'T$id', path: '/m/$id.mp3'),
  ];

  /// Lance [body] avec un lecteur qui joue le premier morceau.
  void withHandler(
    void Function(
      FakeAsync async,
      MelodixAudioHandler handler,
      FakeAudioPlayer player,
    )
    body,
  ) => fakeAsync((async) {
    final start = DateTime(2026, 12, 3, 23);
    final player = FakeAudioPlayer();
    final handler = MelodixAudioHandler(
      player: player,
      queue: QueueManager(),
      session: FakePlaybackSessionRepository(),
      library: FakeLibraryRepository(),
      history: FakeHistoryRepository(),
      clock: () => start.add(async.elapsed),
    );
    handler.playTracks(tracks);
    async.flushMicrotasks();
    body(async, handler, player);
    handler.dispose();
    async.flushMicrotasks();
  });

  test('compte à rebours : baisse du volume puis pause à l’heure', () {
    withHandler((async, handler, player) {
      final statuses = <SleepTimerStatus>[];
      handler.sleepTimerStream.listen(statuses.add);
      handler.startSleepTimer(const Duration(minutes: 1));
      async.flushMicrotasks();
      expect(
        handler.sleepTimer,
        const SleepTimerCountdown(
          remaining: Duration(minutes: 1),
          total: Duration(minutes: 1),
        ),
      );

      async.elapse(const Duration(seconds: 30));
      expect(player.volume, 1);
      expect(
        (handler.sleepTimer as SleepTimerCountdown).remaining,
        const Duration(seconds: 30),
      );

      async.elapse(const Duration(seconds: 15));
      expect(player.volume, closeTo(0.5, 0.01));
      expect(handler.info.status, PlaybackStatus.playing);

      // Échéance : pause à la seconde près, volume rétabli.
      async.elapse(const Duration(seconds: 15, milliseconds: 250));
      expect(handler.info.status, PlaybackStatus.paused);
      expect(player.volume, 1);
      expect(handler.sleepTimer, const SleepTimerOff());
      // Un état par seconde (1:00 à 0:01), sans doublon.
      expect(statuses.first, const SleepTimerOff());
      expect(statuses.last, const SleepTimerOff());
      expect(statuses.whereType<SleepTimerCountdown>(), hasLength(60));
    });
  });

  test('fin du morceau : baisse finale, suivant chargé en pause', () {
    withHandler((async, handler, player) {
      handler.startSleepTimerAtEndOfTrack();
      async.flushMicrotasks();
      expect(handler.sleepTimer, const SleepTimerEndOfTrack());

      player.currentPosition = const Duration(minutes: 2, seconds: 50);
      async.elapse(const Duration(milliseconds: 250));
      expect(player.volume, closeTo(1 / 3, 0.01));

      player.complete();
      async.flushMicrotasks();
      expect(handler.info.currentTrack, tracks[1]);
      expect(handler.info.status, PlaybackStatus.paused);
      expect(player.state.playing, isFalse);
      expect(player.volume, 1);
      expect(handler.sleepTimer, const SleepTimerOff());

      // Le minuteur est terminé : la suite enchaîne de nouveau.
      handler.play();
      async.flushMicrotasks();
      player.complete();
      async.flushMicrotasks();
      expect(handler.info.currentTrack, tracks[2]);
      expect(handler.info.status, PlaybackStatus.playing);
    });
  });

  test('fin du morceau sur le dernier morceau : arrêt en fin de file', () {
    withHandler((async, handler, player) {
      handler
        ..skipToQueueItem(2)
        ..startSleepTimerAtEndOfTrack();
      async.flushMicrotasks();
      player.complete();
      async.flushMicrotasks();
      expect(handler.info.status, PlaybackStatus.completed);
      expect(handler.sleepTimer, const SleepTimerOff());
    });
  });

  test('annulation : volume rétabli, la lecture continue', () {
    withHandler((async, handler, player) {
      handler.startSleepTimer(const Duration(minutes: 30));
      async.elapse(const Duration(minutes: 29, seconds: 50));
      expect(player.volume, lessThan(1));

      handler.cancelSleepTimer();
      async.flushMicrotasks();
      expect(player.volume, 1);
      expect(handler.sleepTimer, const SleepTimerOff());

      async.elapse(const Duration(minutes: 1));
      expect(handler.info.status, PlaybackStatus.playing);
    });
  });

  test('un nouveau minuteur remplace le précédent', () {
    withHandler((async, handler, player) {
      handler
        ..startSleepTimer(const Duration(minutes: 1))
        ..startSleepTimerAtEndOfTrack();
      async.flushMicrotasks();
      expect(handler.sleepTimer, const SleepTimerEndOfTrack());

      handler.startSleepTimer(const Duration(minutes: 5));
      async.elapse(const Duration(minutes: 2));
      expect(handler.info.status, PlaybackStatus.playing);
      expect(
        (handler.sleepTimer as SleepTimerCountdown).total,
        const Duration(minutes: 5),
      );
      async.elapse(const Duration(minutes: 3, seconds: 1));
      expect(handler.info.status, PlaybackStatus.paused);
    });
  });

  test('lecture déjà en pause à l’échéance : reste en pause', () {
    withHandler((async, handler, player) {
      handler
        ..pause()
        ..startSleepTimer(const Duration(minutes: 1));
      async.elapse(const Duration(minutes: 2));
      expect(handler.info.status, PlaybackStatus.paused);
      expect(handler.sleepTimer, const SleepTimerOff());
      expect(player.volume, 1);
    });
  });
}
