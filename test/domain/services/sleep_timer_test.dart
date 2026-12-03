import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/domain/services/sleep_timer.dart';

void main() {
  late DateTime now;
  late SleepTimer timer;

  setUp(() {
    now = DateTime(2026, 12, 3, 23);
    timer = SleepTimer(clock: () => now);
  });

  test('inactif par défaut', () {
    expect(timer.isActive, isFalse);
    expect(timer.isDue, isFalse);
    expect(timer.status, const SleepTimerOff());
    expect(timer.volume(), 1);
  });

  test('compte à rebours : temps restant arrondi, échéance', () {
    timer.start(const Duration(minutes: 15));
    expect(timer.isActive, isTrue);
    expect(
      timer.status,
      const SleepTimerCountdown(
        remaining: Duration(minutes: 15),
        total: Duration(minutes: 15),
      ),
    );

    now = now.add(const Duration(minutes: 5, milliseconds: 400));
    final status = timer.status as SleepTimerCountdown;
    expect(status.remaining, const Duration(minutes: 9, seconds: 60));
    expect(status.progress, closeTo(1 / 3, 0.01));
    expect(timer.isDue, isFalse);

    now = now.add(const Duration(minutes: 10));
    expect(timer.isDue, isTrue);
    expect((timer.status as SleepTimerCountdown).remaining, Duration.zero);
  });

  test('baisse progressive du volume sur les 30 dernières secondes', () {
    timer.start(const Duration(minutes: 1));
    expect(timer.volume(), 1);
    now = now.add(const Duration(seconds: 30));
    expect(timer.volume(), 1);
    now = now.add(const Duration(seconds: 15));
    expect(timer.volume(), closeTo(0.5, 0.001));
    now = now.add(const Duration(seconds: 15));
    expect(timer.volume(), 0);
  });

  test('fin du morceau : volume selon le temps restant du morceau', () {
    timer.startEndOfTrack();
    expect(timer.isEndOfTrack, isTrue);
    expect(timer.isDue, isFalse);
    expect(timer.status, const SleepTimerEndOfTrack());
    expect(timer.volume(), 1);
    expect(timer.volume(trackRemaining: const Duration(minutes: 2)), 1);
    expect(
      timer.volume(trackRemaining: const Duration(seconds: 6)),
      closeTo(0.2, 0.001),
    );
    expect(timer.volume(trackRemaining: Duration.zero), 0);
  });

  test('relance et annulation', () {
    timer
      ..startEndOfTrack()
      ..start(const Duration(minutes: 30));
    expect(timer.isEndOfTrack, isFalse);
    expect(timer.status, isA<SleepTimerCountdown>());

    timer.cancel();
    expect(timer.isActive, isFalse);
    expect(timer.status, const SleepTimerOff());
  });

  test('égalité des états', () {
    expect(const SleepTimerOff().hashCode, const SleepTimerOff().hashCode);
    expect(
      const SleepTimerEndOfTrack().hashCode,
      const SleepTimerEndOfTrack().hashCode,
    );
    expect(
      const SleepTimerCountdown(
        remaining: Duration.zero,
        total: Duration.zero,
      ).progress,
      1,
    );
    expect(
      const SleepTimerCountdown(
        remaining: Duration(seconds: 1),
        total: Duration(seconds: 2),
      ).hashCode,
      const SleepTimerCountdown(
        remaining: Duration(seconds: 1),
        total: Duration(seconds: 2),
      ).hashCode,
    );
  });
}
