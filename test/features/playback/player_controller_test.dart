import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    for (var id = 1; id <= 3; id++)
      buildTrack(id: id, title: 'T$id', path: '/m/$id.mp3'),
  ];
  late AppFakes fakes;
  late ProviderContainer container;

  setUp(() {
    fakes = AppFakes();
    container = ProviderContainer.test(overrides: fakes.overrides);
    container
      ..listen(playerControllerProvider, (_, _) {})
      ..listen(currentTrackIdProvider, (_, _) {});
  });

  PlayerController controller() =>
      container.read(playerControllerProvider.notifier);

  Future<PlaybackInfo> info() async {
    await pumpEventQueue();
    return container.read(playerControllerProvider).requireValue;
  }

  test('état initial : rien en lecture', () async {
    expect((await info()).currentTrack, isNull);
    expect(container.read(currentTrackIdProvider), isNull);
  });

  test('lire, mettre en pause, suivant, précédent', () async {
    await controller().playTracks(tracks, 1);
    expect((await info()).currentTrack!.id, 2);
    expect((await info()).isPlaying, isTrue);
    expect(container.read(currentTrackIdProvider), 2);

    await controller().togglePlayPause();
    expect((await info()).status, PlaybackStatus.paused);

    await controller().next();
    expect((await info()).currentTrack!.id, 3);

    await controller().previous();
    expect((await info()).currentTrack!.id, 2);
  });

  test('aléatoire et cycle de répétition', () async {
    await controller().playTracks(tracks, 0);

    await controller().toggleShuffle();
    expect((await info()).shuffle, isTrue);
    await controller().toggleShuffle();
    expect((await info()).shuffle, isFalse);

    await controller().cycleRepeat();
    expect((await info()).repeatMode, PlaybackRepeat.all);
    await controller().cycleRepeat();
    expect((await info()).repeatMode, PlaybackRepeat.one);
    await controller().cycleRepeat();
    expect((await info()).repeatMode, PlaybackRepeat.off);
  });

  test('déplacement, lire ensuite et ajouter à la fin', () async {
    container.listen(playbackPositionProvider, (_, _) {});
    await controller().playTracks([tracks.first], 0);

    await controller().seek(const Duration(seconds: 30));
    await pumpEventQueue();
    expect(
      container.read(playbackPositionProvider).value,
      const Duration(seconds: 30),
    );

    await controller().playNext(tracks[2]);
    await controller().addToEnd(tracks[1]);
    expect((await info()).queue.map((track) => track.id), [1, 3, 2]);
  });

  test('un fichier sauté est signalé', () async {
    final skipped = <int>[];
    container.listen(skippedTrackProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        skipped.add(value.id);
      }
    });
    fakes.player.failing.add('/m/1.mp3');

    await controller().playTracks(tracks, 0);
    await pumpEventQueue();

    expect(skipped, [1]);
    expect((await info()).currentTrack!.id, 2);
  });
}
