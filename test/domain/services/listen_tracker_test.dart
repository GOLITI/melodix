import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/services/listen_tracker.dart';

void main() {
  late DateTime now;
  late List<ListenEvent> events;
  late ListenTracker tracker;

  setUp(() {
    now = DateTime(2026, 12, 3, 10);
    events = [];
    tracker = ListenTracker(onEvent: events.add, clock: () => now);
  });

  void advance(Duration duration) {
    now = now.add(duration);
    tracker.tick();
  }

  List<ListenQualified> qualified() =>
      events.whereType<ListenQualified>().toList();
  List<ListenFinished> finished() =>
      events.whereType<ListenFinished>().toList();

  test('seuil : 30 s, ou la moitié d’un morceau plus court', () {
    expect(
      ListenTracker.thresholdFor(const Duration(minutes: 4)),
      const Duration(seconds: 30),
    );
    expect(
      ListenTracker.thresholdFor(const Duration(seconds: 40)),
      const Duration(seconds: 20),
    );
    expect(
      ListenTracker.thresholdFor(const Duration(minutes: 1)),
      const Duration(seconds: 30),
    );
    expect(ListenTracker.thresholdFor(Duration.zero), ListenTracker.minimum);
  });

  test('comptée une seule fois dès 30 s, terminée à la fin du morceau', () {
    tracker
      ..start(1, const Duration(minutes: 3))
      ..setPlaying(playing: true);
    final startedAt = now;
    advance(const Duration(seconds: 29));
    expect(events, isEmpty);

    advance(const Duration(seconds: 1));
    expect(qualified(), hasLength(1));
    expect(qualified().single.trackId, 1);
    expect(qualified().single.startedAt, startedAt);
    expect(qualified().single.listened, const Duration(seconds: 30));

    advance(const Duration(seconds: 60));
    expect(qualified(), hasLength(1));

    tracker.finish(completed: true);
    expect(finished().single.listened, const Duration(seconds: 90));
    expect(finished().single.completed, isTrue);
  });

  test('moins de 30 s : aucune écoute', () {
    tracker
      ..start(1, const Duration(minutes: 3))
      ..setPlaying(playing: true);
    advance(const Duration(seconds: 20));
    tracker.start(2, const Duration(minutes: 3));
    expect(events, isEmpty);
  });

  test('morceau court : comptée à la moitié de sa durée', () {
    tracker
      ..start(1, const Duration(seconds: 20))
      ..setPlaying(playing: true);
    advance(const Duration(seconds: 10));
    expect(qualified(), hasLength(1));
  });

  test('pause puis reprise : une seule écoute, pause non comptée', () {
    tracker
      ..start(1, const Duration(minutes: 3))
      ..setPlaying(playing: true);
    advance(const Duration(seconds: 20));
    tracker.setPlaying(playing: false);
    advance(const Duration(minutes: 10));
    expect(events, isEmpty);

    tracker.setPlaying(playing: true);
    advance(const Duration(seconds: 15));
    tracker
      ..setPlaying(playing: false)
      ..setPlaying(playing: true);
    advance(const Duration(seconds: 15));
    tracker.finish();

    expect(qualified(), hasLength(1));
    expect(qualified().single.listened, const Duration(seconds: 35));
    expect(finished().single.listened, const Duration(seconds: 50));
    expect(finished().single.completed, isFalse);
  });

  test('seuil franchi au moment de la pause ou de la fin', () {
    tracker
      ..start(1, const Duration(minutes: 3))
      ..setPlaying(playing: true);
    now = now.add(const Duration(seconds: 31));
    tracker.setPlaying(playing: false);
    expect(qualified(), hasLength(1));

    tracker
      ..start(2, const Duration(minutes: 3))
      ..setPlaying(playing: true);
    now = now.add(const Duration(seconds: 45));
    tracker.finish(completed: true);
    expect(qualified().map((e) => e.trackId), [1, 2]);
    expect(finished().map((e) => e.trackId), [1, 2]);
  });

  test('répétition : une nouvelle écoute à chaque tour', () {
    for (var lap = 0; lap < 3; lap++) {
      tracker
        ..start(7, const Duration(seconds: 40))
        ..setPlaying(playing: true);
      advance(const Duration(seconds: 40));
      tracker
        ..setPlaying(playing: false)
        ..finish(completed: true);
    }
    expect(qualified(), hasLength(3));
    expect(finished(), hasLength(3));
  });

  test('sans session ou jamais lu : aucun événement', () {
    tracker
      ..setPlaying(playing: true)
      ..tick()
      ..finish();
    tracker.start(1, const Duration(minutes: 3));
    advance(const Duration(minutes: 5));
    tracker.finish();
    expect(events, isEmpty);
  });

  test('100 morceaux enchaînés : exactement 100 écoutes, sans doublon', () {
    for (var id = 1; id <= 100; id++) {
      tracker
        ..start(id, const Duration(minutes: 2))
        ..setPlaying(playing: true);
      for (var second = 0; second < 120; second += 5) {
        advance(const Duration(seconds: 5));
      }
      tracker.setPlaying(playing: false);
      if (id.isEven) {
        tracker.finish(completed: true);
      }
    }
    tracker.finish();
    expect(qualified().map((e) => e.trackId), [
      for (var i = 1; i <= 100; i++) i,
    ]);
    expect(finished().map((e) => e.trackId), [
      for (var i = 1; i <= 100; i++) i,
    ]);
  });
}
