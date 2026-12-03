import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/services/audio_player_port.dart';
import 'package:melodix/domain/services/queue_manager.dart';

import '../../helpers/history_fakes.dart';
import '../../helpers/library_fakes.dart';
import '../../helpers/playback_fakes.dart';

void main() {
  final tracks = [
    for (var id = 1; id <= 4; id++)
      buildTrack(id: id, title: 'T$id', path: '/m/$id.mp3'),
  ];
  late FakeAudioPlayer player;
  late FakePlaybackSessionRepository session;
  late FakeLibraryRepository library;
  late FakeHistoryRepository history;
  late DateTime now;
  late MelodixAudioHandler handler;
  late List<Track> skipped;

  setUp(() {
    player = FakeAudioPlayer();
    session = FakePlaybackSessionRepository();
    library = FakeLibraryRepository();
    now = DateTime(2026, 12, 3, 10);
    history = FakeHistoryRepository()
      ..lookup = (id) => tracks.where((track) => track.id == id).firstOrNull;
    handler = MelodixAudioHandler(
      player: player,
      queue: QueueManager(random: Random(1)),
      session: session,
      library: library,
      history: history,
      clock: () => now,
    );
    skipped = [];
    handler.skippedTracks.listen(skipped.add);
  });

  tearDown(() => handler.dispose());

  int? currentId() => handler.info.currentTrack?.id;

  test('lire une liste : file remplacée, morceau choisi joué', () async {
    await handler.playTracks(tracks, startIndex: 1);

    expect(currentId(), 2);
    expect(handler.info.status, PlaybackStatus.playing);
    expect(handler.info.duration, const Duration(minutes: 3));
    expect(player.loaded, ['/m/2.mp3']);
    expect(session.savedTracks, tracks);
    expect(session.savedIndex, 1);
    expect(handler.mediaItem.value!.title, 'T2');
    expect(handler.queue.value, hasLength(4));
    expect(handler.playbackState.value.playing, isTrue);
    expect(handler.playbackState.value.queueIndex, 1);
  });

  test('lecture aléatoire d’une liste : mode publié, lecture lancée', () async {
    await handler.playShuffled(tracks);

    expect(handler.info.shuffle, isTrue);
    expect(handler.info.status, PlaybackStatus.playing);
    expect(player.loaded, hasLength(1));
    expect(session.savedTracks, hasLength(4));
  });

  test('pause, lecture et bascule', () async {
    await handler.playTracks(tracks);

    await handler.togglePlayPause();
    expect(handler.info.status, PlaybackStatus.paused);
    expect(handler.playbackState.value.controls[1], MediaControl.play);

    await handler.togglePlayPause();
    expect(handler.info.status, PlaybackStatus.playing);
  });

  test('suivant et précédent (règle des 3 secondes)', () async {
    await handler.playTracks(tracks);

    await handler.skipToNext();
    expect(currentId(), 2);

    player.currentPosition = const Duration(seconds: 10);
    await handler.skipToPrevious();
    expect(currentId(), 2);
    expect(player.position, Duration.zero);

    await handler.skipToPrevious();
    expect(currentId(), 1);
  });

  test('fin de morceau : enchaînement, puis arrêt en fin de file', () async {
    await handler.playTracks(tracks, startIndex: 3);
    await handler.skipToQueueItem(2);
    expect(currentId(), 3);

    player.complete();
    await pumpEventQueue();
    expect(currentId(), 4);
    expect(handler.info.status, PlaybackStatus.playing);

    player.complete();
    await pumpEventQueue();
    expect(currentId(), 4);
    expect(handler.info.status, PlaybackStatus.completed);

    await handler.play();
    expect(player.position, Duration.zero);
    expect(handler.info.status, PlaybackStatus.playing);
  });

  test('répétition d’un morceau : le même morceau recommence', () async {
    await handler.playTracks(tracks);
    await handler.setRepeat(PlaybackRepeat.one);

    player.complete();
    await pumpEventQueue();

    expect(currentId(), 1);
    expect(player.loaded, ['/m/1.mp3', '/m/1.mp3']);
    expect(session.savedRepeat, PlaybackRepeat.one);
  });

  test('fichier défectueux : sauté, signalé, marqué indisponible', () async {
    player.failing.add('/m/2.mp3');
    await handler.playTracks(tracks);

    await handler.skipToNext();

    expect(currentId(), 3);
    expect(skipped.map((track) => track.id), [2]);
    expect(library.markedUnavailable, ['/m/2.mp3']);
  });

  test('tous les fichiers défectueux : lecture arrêtée', () async {
    player.failing.addAll(tracks.map((track) => track.filePath));

    await handler.playTracks(tracks);

    expect(handler.info.status, PlaybackStatus.idle);
    expect(skipped, hasLength(4));
  });

  test('aléatoire et répétition publiés vers le système', () async {
    await handler.playTracks(tracks, startIndex: 2);

    await handler.setShuffleMode(AudioServiceShuffleMode.all);
    expect(handler.info.shuffle, isTrue);
    expect(currentId(), 3);
    expect(handler.info.currentIndex, 0);
    expect(
      handler.playbackState.value.shuffleMode,
      AudioServiceShuffleMode.all,
    );

    await handler.setRepeatMode(AudioServiceRepeatMode.group);
    expect(handler.info.repeatMode, PlaybackRepeat.all);
    await handler.setRepeatMode(AudioServiceRepeatMode.one);
    expect(handler.playbackState.value.repeatMode, AudioServiceRepeatMode.one);
    await handler.setRepeatMode(AudioServiceRepeatMode.none);
    expect(handler.info.repeatMode, PlaybackRepeat.off);

    await handler.setShuffle(false);
    expect(handler.info.queue.map((track) => track.id), [1, 2, 3, 4]);
  });

  test('lire ensuite et ajouter à la fin', () async {
    final extra = buildTrack(id: 9, path: '/m/9.mp3');
    await handler.playNext([extra]);
    expect(currentId(), 9);
    expect(handler.info.status, PlaybackStatus.playing);

    await handler.addToEnd(tracks);
    await handler.playNext([tracks.last]);

    expect(handler.info.queue.map((track) => track.id), [9, 4, 1, 2, 3, 4]);
    expect(player.loaded, ['/m/9.mp3']);
  });

  test('édition de la file sans recharger le morceau courant', () async {
    await handler.playTracks(tracks, startIndex: 1);
    final saves = session.saveQueueCalls;

    await handler.moveQueueItem(3, 2);
    expect(handler.info.queue.map((track) => track.id), [1, 2, 4, 3]);

    await handler.removeQueueItemAt(3);
    expect(handler.info.queue.map((track) => track.id), [1, 2, 4]);

    await handler.insertQueueTrack(3, tracks[2]);
    expect(handler.info.queue.map((track) => track.id), [1, 2, 4, 3]);
    expect(handler.info.entryIds.toSet(), hasLength(4));

    // Le morceau courant ne peut pas être retiré ; index invalides ignorés.
    await handler.removeQueueItemAt(1);
    await handler.removeQueueItemAt(9);
    await handler.moveQueueItem(0, 9);
    expect(handler.info.queue, hasLength(4));

    await handler.clearUpcoming();
    expect(handler.info.queue.map((track) => track.id), [1, 2]);

    expect(currentId(), 2);
    expect(handler.info.status, PlaybackStatus.playing);
    expect(player.loaded, ['/m/2.mp3']);
    expect(session.saveQueueCalls, greaterThan(saves));
    expect(session.savedTracks.map((track) => track.id), [1, 2]);
  });

  test('réinsertion dans une file vide : chargée en pause', () async {
    await handler.insertQueueTrack(0, tracks.first);

    expect(currentId(), 1);
    expect(handler.info.status, PlaybackStatus.paused);
  });

  test('déplacement dans le morceau et arrêt', () async {
    await handler.playTracks(tracks);

    await handler.seek(const Duration(seconds: 42));
    expect(session.savedPosition, const Duration(seconds: 42));

    await handler.stop();
    expect(handler.info.status, PlaybackStatus.idle);
    expect(player.state.phase, PlayerPhase.idle);

    await handler.play();
    expect(handler.info.status, PlaybackStatus.playing);
  });

  test('la position est enregistrée toutes les 5 secondes', () async {
    await handler.playTracks(tracks);

    player.currentPosition = const Duration(seconds: 3);
    await pumpEventQueue();
    expect(session.savedPosition, Duration.zero);

    player.currentPosition = const Duration(seconds: 6);
    await pumpEventQueue();
    expect(session.savedPosition, const Duration(seconds: 6));
  });

  test('restauration de session : en pause, à la bonne position', () async {
    session.stored = PlaybackSession(
      tracks: tracks,
      originalPositions: const [0, 1, 2, 3],
      currentIndex: 2,
      position: const Duration(seconds: 75),
      shuffle: false,
      repeatMode: PlaybackRepeat.all,
    );

    await handler.restoreSession();

    expect(currentId(), 3);
    expect(handler.info.status, PlaybackStatus.paused);
    expect(handler.info.repeatMode, PlaybackRepeat.all);
    expect(player.position, const Duration(seconds: 75));
  });

  test('restauration : aucune session ou erreur, rien ne change', () async {
    await handler.restoreSession();
    expect(handler.info, PlaybackInfo.empty);

    session.error = const DatabaseFailure('lecture');
    await handler.restoreSession();
    expect(handler.info, PlaybackInfo.empty);
  });

  test('erreurs d’enregistrement : la lecture continue', () async {
    session.error = const DatabaseFailure('écriture');
    library.unavailableError = const DatabaseFailure('écriture');
    player.failing.add('/m/1.mp3');

    await handler.playTracks(tracks);

    expect(currentId(), 2);
    expect(handler.info.status, PlaybackStatus.playing);
  });

  test('commandes sans file : sans effet', () async {
    await handler.play();
    await handler.skipToNext();
    await handler.skipToQueueItem(3);

    expect(handler.info, PlaybackInfo.empty);
  });

  test('1 000 changements de morceau enchaînés sans blocage', () async {
    await handler.playTracks(tracks);
    await handler.setRepeat(PlaybackRepeat.all);

    await Future.wait([
      for (var index = 0; index < 1000; index++)
        index.isEven ? handler.skipToNext() : handler.skipToPrevious(),
    ]);
    for (var index = 0; index < 1000; index++) {
      await handler.skipToNext();
    }

    expect(handler.info.status, PlaybackStatus.playing);
    expect(currentId(), 1);
  });

  test('le flux d’état émet l’état courant puis les changements', () async {
    final states = <PlaybackStatus>[];
    final subscription = handler.infoStream.listen(
      (info) => states.add(info.status),
    );

    await handler.playTracks(tracks);
    await subscription.cancel();

    expect(states.first, PlaybackStatus.idle);
    expect(states, contains(PlaybackStatus.playing));
  });

  group('morceaux supprimés', () {
    test('hors du morceau courant : retirés sans interrompre', () async {
      await handler.playTracks(tracks);
      await handler.removeTracks({2, 4});

      expect(handler.info.queue.map((track) => track.id), [1, 3]);
      expect(currentId(), 1);
      expect(player.loaded, ['/m/1.mp3']);
      expect(session.savedTracks, hasLength(2));
    });

    test('morceau courant : le suivant est chargé et joué', () async {
      await handler.playTracks(tracks, startIndex: 1);
      await handler.removeTracks({2});

      expect(currentId(), 3);
      expect(handler.info.status, PlaybackStatus.playing);
      expect(player.loaded.last, '/m/3.mp3');
    });

    test('toute la file : lecture arrêtée', () async {
      await handler.playTracks(tracks);
      await handler.removeTracks({1, 2, 3, 4});

      expect(handler.info.queue, isEmpty);
      expect(handler.info.status, PlaybackStatus.idle);
      expect(session.savedTracks, isEmpty);
    });
  });

  group('historique d’écoute', () {
    /// Avance l'horloge pendant la lecture, par pas de 5 secondes.
    void play(Duration duration) {
      for (
        var elapsed = Duration.zero;
        elapsed < duration;
        elapsed += const Duration(seconds: 5)
      ) {
        now = now.add(const Duration(seconds: 5));
        player.currentPosition = player.position + const Duration(seconds: 5);
      }
    }

    Future<void> finishTrack() async {
      player.complete();
      await pumpEventQueue();
      await handler.historyWrites;
    }

    test(
      'écoute enregistrée après 30 s, puis complétée en fin de morceau',
      () async {
        await handler.playTracks(tracks);
        final startedAt = now;
        play(const Duration(seconds: 25));
        await handler.historyWrites;
        expect(history.entries, isEmpty);

        play(const Duration(seconds: 5));
        await handler.historyWrites;
        expect(history.entries.single.track.id, 1);
        expect(history.entries.single.playedAt, startedAt);
        expect(history.entries.single.completed, isFalse);

        play(const Duration(seconds: 60));
        await finishTrack();
        expect(history.entries.single.completed, isTrue);
        expect(history.entries.single.listened, const Duration(seconds: 90));
        expect(currentId(), 2);
      },
    );

    test('pause et reprise : une seule écoute', () async {
      await handler.playTracks(tracks);
      play(const Duration(seconds: 20));
      await handler.pause();
      now = now.add(const Duration(minutes: 5));
      await handler.play();
      play(const Duration(seconds: 20));
      await handler.skipToNext();
      await handler.historyWrites;

      expect(history.entries, hasLength(1));
      expect(history.entries.single.listened, const Duration(seconds: 40));
    });

    test('morceau passé trop tôt : aucune écoute', () async {
      await handler.playTracks(tracks);
      play(const Duration(seconds: 10));
      await handler.skipToNext();
      await handler.stop();
      await handler.historyWrites;
      expect(history.entries, isEmpty);
    });

    test('répétition d’un morceau : une écoute par tour', () async {
      await handler.playTracks(tracks);
      await handler.setRepeat(PlaybackRepeat.one);
      for (var lap = 0; lap < 3; lap++) {
        play(const Duration(seconds: 40));
        await finishTrack();
      }
      expect(history.entries, hasLength(3));
      expect(history.entries.every((e) => e.track.id == 1), isTrue);
      expect(history.entries.every((e) => e.completed), isTrue);
    });

    test('relance après la fin de la file : nouvelle écoute', () async {
      await handler.playTracks([tracks.first]);
      play(const Duration(seconds: 40));
      await finishTrack();
      expect(handler.info.status, PlaybackStatus.completed);

      await handler.play();
      play(const Duration(seconds: 40));
      await handler.stop();
      await handler.historyWrites;
      expect(history.entries, hasLength(2));
    });

    test('100 morceaux enchaînés : 100 écoutes, ni doublon ni oubli', () async {
      final hundred = [
        for (var id = 1; id <= 100; id++)
          buildTrack(id: id, title: 'T$id', path: '/m/$id.mp3'),
      ];
      history.lookup = (id) => hundred[id - 1];
      await handler.playTracks(hundred);
      for (var index = 0; index < 100; index++) {
        play(const Duration(seconds: 60));
        await finishTrack();
      }
      final ids = history.entries.reversed.map((e) => e.track.id).toList();
      expect(ids, [for (var id = 1; id <= 100; id++) id]);
      expect(history.entries.every((e) => e.completed), isTrue);
    });

    test('écriture en échec : lecture poursuivie, rien d’enregistré', () async {
      history.writeError = const DatabaseFailure('disque plein');
      await handler.playTracks(tracks);
      play(const Duration(seconds: 40));
      await finishTrack();

      expect(history.entries, isEmpty);
      expect(currentId(), 2);
      expect(handler.info.status, PlaybackStatus.playing);
    });
  });
}
