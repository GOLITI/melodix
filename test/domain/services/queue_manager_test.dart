import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/domain/services/queue_manager.dart';

import '../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    for (var id = 1; id <= 5; id++) buildTrack(id: id, title: 'T$id'),
  ];
  late QueueManager queue;

  List<int> ids([List<Track>? list]) => [
    for (final track in list ?? queue.tracks) track.id,
  ];

  setUp(() => queue = QueueManager(random: Random(42)));

  group('file', () {
    test('vide par défaut', () {
      expect(queue.isEmpty, isTrue);
      expect(queue.current, isNull);
      expect(queue.currentIndex, isNull);
      expect(queue.currentEntryId, isNull);
      expect(queue.next(), isFalse);
      expect(queue.previous(Duration.zero), isFalse);
    });

    test('remplacer positionne sur le morceau choisi', () {
      queue.replace(tracks, startIndex: 2);

      expect(ids(), [1, 2, 3, 4, 5]);
      expect(queue.current!.id, 3);
      expect(queue.originalPositions, [0, 1, 2, 3, 4]);
    });

    test('remplacer par une liste vide vide la file', () {
      queue
        ..replace(tracks)
        ..replace([]);

      expect(queue.isEmpty, isTrue);
    });

    test('index de départ invalide refusé', () {
      expect(() => queue.replace(tracks, startIndex: 5), throwsRangeError);
    });
  });

  group('suivant / précédent', () {
    setUp(() => queue.replace(tracks, startIndex: 3));

    test('suivant avance puis s’arrête en fin de file', () {
      expect(queue.next(), isTrue);
      expect(queue.current!.id, 5);
      expect(queue.next(), isFalse);
      expect(queue.current!.id, 5);
    });

    test('répétition de la file : retour au début', () {
      queue
        ..repeatMode = PlaybackRepeat.all
        ..skipTo(4);

      expect(queue.next(), isTrue);
      expect(queue.current!.id, 1);
    });

    test('répétition d’un morceau : seulement en enchaînement automatique', () {
      queue.repeatMode = PlaybackRepeat.one;

      expect(queue.next(userInitiated: false), isTrue);
      expect(queue.current!.id, 4);
      expect(queue.next(), isTrue);
      expect(queue.current!.id, 5);
    });

    test('précédent après 3 secondes : début du morceau', () {
      expect(queue.previous(const Duration(seconds: 4)), isFalse);
      expect(queue.current!.id, 4);
    });

    test('précédent dans les 3 premières secondes : morceau précédent', () {
      expect(queue.previous(const Duration(seconds: 3)), isTrue);
      expect(queue.current!.id, 3);
    });

    test('précédent sur le premier morceau', () {
      queue.skipTo(0);
      expect(queue.previous(Duration.zero), isFalse);

      queue.repeatMode = PlaybackRepeat.all;
      expect(queue.previous(Duration.zero), isTrue);
      expect(queue.current!.id, 5);
    });

    test('skipTo valide l’index', () {
      queue.skipTo(1);
      expect(queue.current!.id, 2);
      expect(() => queue.skipTo(9), throwsRangeError);
    });
  });

  group('aléatoire', () {
    test('lecture aléatoire d’une liste : départ tiré au hasard', () {
      queue.replaceShuffled(tracks);

      expect(queue.shuffle, isTrue);
      expect(queue.currentIndex, 0);
      expect(ids()..sort(), [1, 2, 3, 4, 5]);
      expect(ids(), isNot([1, 2, 3, 4, 5]));

      queue.setShuffle(false);
      expect(ids(), [1, 2, 3, 4, 5]);
    });

    test('lecture aléatoire d’une liste vide : file vide', () {
      queue.replaceShuffled(const []);

      expect(queue.isEmpty, isTrue);
    });

    test('sans répétition, morceau courant en tête', () {
      queue
        ..replace(tracks, startIndex: 2)
        ..setShuffle(true);

      expect(queue.shuffle, isTrue);
      expect(queue.currentIndex, 0);
      expect(queue.current!.id, 3);
      expect(ids()..sort(), [1, 2, 3, 4, 5]);
      expect(ids(), isNot([1, 2, 3, 4, 5]));
    });

    test('désactivé : ordre d’origine restauré, même morceau courant', () {
      queue
        ..replace(tracks, startIndex: 2)
        ..setShuffle(true)
        ..next()
        ..next();
      final playing = queue.current!.id;

      queue.setShuffle(false);

      expect(ids(), [1, 2, 3, 4, 5]);
      expect(queue.current!.id, playing);
      expect(queue.currentIndex, playing - 1);
    });

    test('actif avant de remplacer : nouvelle file mélangée', () {
      queue
        ..setShuffle(true)
        ..replace(tracks, startIndex: 4);

      expect(queue.current!.id, 5);
      expect(queue.currentIndex, 0);
      expect(queue.originalPositions.first, 4);
    });

    test('rebasculer dans le même état ne change rien', () {
      queue
        ..replace(tracks)
        ..setShuffle(false);
      expect(ids(), [1, 2, 3, 4, 5]);

      final empty = QueueManager()..setShuffle(true);
      expect(empty.shuffle, isTrue);
      expect(empty.isEmpty, isTrue);
    });

    test('positions d’origine reflètent l’ordre avant mélange', () {
      queue
        ..replace(tracks)
        ..setShuffle(true);

      final positions = queue.originalPositions;
      for (var index = 0; index < positions.length; index++) {
        expect(tracks[positions[index]].id, queue.tracks[index].id);
      }
    });
  });

  group('lire ensuite / ajouter à la fin', () {
    final extra = [buildTrack(id: 10), buildTrack(id: 11)];

    test('lire ensuite : juste après le morceau courant', () {
      queue
        ..replace(tracks, startIndex: 1)
        ..playNext(extra);

      expect(ids(), [1, 2, 10, 11, 3, 4, 5]);
      expect(queue.current!.id, 2);
      queue.next();
      expect(queue.current!.id, 10);
    });

    test('lire ensuite en aléatoire : conservé dans l’ordre d’origine', () {
      queue
        ..replace(tracks, startIndex: 1)
        ..setShuffle(true)
        ..playNext(extra);

      expect(ids().sublist(0, 3), [2, 10, 11]);
      queue.setShuffle(false);
      expect(ids(), [1, 2, 10, 11, 3, 4, 5]);
    });

    test('ajouter à la fin', () {
      queue
        ..replace(tracks)
        ..addToEnd(extra);

      expect(ids(), [1, 2, 3, 4, 5, 10, 11]);
    });

    test('sur une file vide : deviennent la file', () {
      queue.playNext(extra);
      expect(ids(), [10, 11]);
      expect(queue.current!.id, 10);

      final other = QueueManager()..addToEnd(extra);
      expect(other.current!.id, 10);
    });

    test('un même morceau peut figurer deux fois', () {
      queue
        ..replace([tracks.first])
        ..addToEnd([tracks.first]);
      final firstEntry = queue.currentEntryId;

      queue.next();

      expect(ids(), [1, 1]);
      expect(queue.currentEntryId, isNot(firstEntry));
    });
  });

  group('édition de la file (F5)', () {
    setUp(() => queue.replace(tracks, startIndex: 1));

    test('identifiants d’entrée stables, distincts pour un doublon', () {
      final before = queue.entryIds;
      queue
        ..addToEnd([tracks.first])
        ..move(4, 2);

      expect(queue.entryIds.toSet(), hasLength(6));
      expect(queue.entryIds.toSet().containsAll(before), isTrue);
    });

    test('insertion à une position : le morceau courant ne change pas', () {
      final removed = queue.tracks[3];
      queue
        ..removeAt(3)
        ..insertAt(3, removed);

      expect(ids(), [1, 2, 3, 4, 5]);
      expect(queue.current!.id, 2);

      queue.insertAt(0, tracks.last);
      expect(ids(), [5, 1, 2, 3, 4, 5]);
      expect(queue.current!.id, 2);
      expect(queue.currentIndex, 2);
      expect(() => queue.insertAt(99, tracks.first), throwsRangeError);
    });

    test('insertion en aléatoire : l’ordre d’origine garde le morceau', () {
      queue
        ..setShuffle(true)
        ..insertAt(1, tracks.first)
        ..setShuffle(false);

      expect(ids(), hasLength(6));
      expect(queue.current!.id, 2);
    });

    test('insertion dans une file vide : elle devient la file', () {
      queue
        ..clear()
        ..insertAt(0, tracks.first);

      expect(ids(), [1]);
      expect(queue.current!.id, 1);
    });

    test('vider la suite : le morceau courant et l’historique restent', () {
      queue.clearUpcoming();

      expect(ids(), [1, 2]);
      expect(queue.current!.id, 2);
      expect(queue.next(), isFalse);

      queue
        ..clear()
        ..clearUpcoming();
      expect(queue.isEmpty, isTrue);
    });
  });

  group('suppression', () {
    setUp(() => queue.replace(tracks, startIndex: 2));

    test('morceaux supprimés : toutes leurs entrées retirées', () {
      queue.addToEnd([tracks[0]]);

      expect(queue.removeTracks({1, 5}), isFalse);
      expect(ids(), [2, 3, 4]);
      expect(queue.current!.id, 3);
    });

    test('morceau courant supprimé : le suivant restant devient courant', () {
      expect(queue.removeTracks({3, 4}), isTrue);
      expect(ids(), [1, 2, 5]);
      expect(queue.current!.id, 5);

      expect(queue.removeTracks({1, 2, 5}), isTrue);
      expect(queue.isEmpty, isTrue);
      expect(queue.current, isNull);
    });

    test('avant le morceau courant', () {
      queue.removeAt(0);

      expect(ids(), [2, 3, 4, 5]);
      expect(queue.current!.id, 3);
    });

    test('après le morceau courant', () {
      queue.removeAt(4);

      expect(queue.current!.id, 3);
      expect(ids(), [1, 2, 3, 4]);
    });

    test('le morceau courant : le suivant le remplace', () {
      queue.removeAt(2);

      expect(queue.current!.id, 4);
    });

    test('le dernier morceau courant : retour au premier', () {
      queue
        ..skipTo(4)
        ..removeAt(4);

      expect(queue.current!.id, 1);
    });

    test('le seul morceau : file vide', () {
      queue
        ..replace([tracks.first])
        ..removeAt(0);

      expect(queue.isEmpty, isTrue);
      expect(queue.current, isNull);
    });

    test('index invalide refusé', () {
      expect(() => queue.removeAt(7), throwsRangeError);
    });
  });

  group('déplacement', () {
    setUp(() => queue.replace(tracks, startIndex: 2));

    test('le morceau courant reste le même', () {
      queue.move(0, 4);

      expect(ids(), [2, 3, 4, 5, 1]);
      expect(queue.current!.id, 3);
      expect(queue.currentIndex, 1);
      expect(queue.originalPositions, [0, 1, 2, 3, 4]);
    });

    test('déplacer le morceau courant', () {
      queue.move(2, 0);

      expect(ids(), [3, 1, 2, 4, 5]);
      expect(queue.currentIndex, 0);
    });

    test('en aléatoire, l’ordre d’origine n’est pas modifié', () {
      queue
        ..setShuffle(true)
        ..move(0, 4)
        ..setShuffle(false);

      expect(ids(), [1, 2, 3, 4, 5]);
    });

    test('index invalides refusés', () {
      expect(() => queue.move(0, 5), throwsRangeError);
      expect(() => queue.move(-1, 0), throwsRangeError);
    });
  });

  group('restauration', () {
    test('restaure ordre de lecture, ordre d’origine et modes', () {
      queue.restore(
        tracks: [tracks[2], tracks[0], tracks[1]],
        originalPositions: [2, 0, 1],
        currentIndex: 1,
        shuffle: true,
        repeatMode: PlaybackRepeat.all,
      );

      expect(ids(), [3, 1, 2]);
      expect(queue.current!.id, 1);
      expect(queue.shuffle, isTrue);
      expect(queue.repeatMode, PlaybackRepeat.all);
      queue.setShuffle(false);
      expect(ids(), [1, 2, 3]);
    });

    test('positions incohérentes : ordre de lecture conservé', () {
      queue.restore(
        tracks: tracks.sublist(0, 3),
        originalPositions: [0, 0, 1],
        currentIndex: 9,
        shuffle: true,
        repeatMode: PlaybackRepeat.off,
      );

      expect(queue.currentIndex, 2);
      queue.setShuffle(false);
      expect(ids(), [1, 2, 3]);
    });

    test('file vide', () {
      queue.restore(
        tracks: const [],
        originalPositions: const [],
        currentIndex: 0,
        shuffle: false,
        repeatMode: PlaybackRepeat.one,
      );

      expect(queue.isEmpty, isTrue);
      expect(queue.currentIndex, isNull);
    });
  });

  test('PlaybackRepeat : cycle et lecture du nom enregistré', () {
    expect(PlaybackRepeat.off.next, PlaybackRepeat.all);
    expect(PlaybackRepeat.all.next, PlaybackRepeat.one);
    expect(PlaybackRepeat.one.next, PlaybackRepeat.off);
    expect(PlaybackRepeat.fromName('one'), PlaybackRepeat.one);
    expect(PlaybackRepeat.fromName('inconnu'), PlaybackRepeat.off);
    expect(PlaybackRepeat.fromName(null), PlaybackRepeat.off);
  });

  test('PlaybackInfo : morceau courant, égalité et copie', () {
    final info = PlaybackInfo(
      status: PlaybackStatus.playing,
      queue: tracks,
      currentIndex: 1,
    );

    expect(info.currentTrack!.id, 2);
    expect(info.isPlaying, isTrue);
    expect(PlaybackInfo.empty.currentTrack, isNull);
    expect(
      info,
      PlaybackInfo(
        status: PlaybackStatus.playing,
        queue: List.of(tracks),
        currentIndex: 1,
      ),
    );
    expect(info.hashCode, info.copyWith().hashCode);
    expect(info, isNot(info.copyWith(status: PlaybackStatus.paused)));
    expect(
      info,
      isNot(
        PlaybackInfo(
          status: PlaybackStatus.playing,
          queue: tracks.reversed.toList(),
          currentIndex: 1,
        ),
      ),
    );
    expect(
      info.copyWith(shuffle: true, repeatMode: PlaybackRepeat.one).repeatMode,
      PlaybackRepeat.one,
    );
  });

  group('durée restante', () {
    test('fin du morceau courant puis morceaux à suivre', () {
      final info = PlaybackInfo(
        queue: tracks.take(3).toList(),
        currentIndex: 1,
        duration: const Duration(minutes: 3),
      );

      expect(info.upcoming.map((track) => track.id), [3]);
      expect(
        info.remaining(const Duration(minutes: 1)),
        const Duration(minutes: 5, seconds: 7),
      );
      expect(
        info.remaining(const Duration(minutes: 9)),
        const Duration(minutes: 3, seconds: 7),
      );
      expect(PlaybackInfo.empty.remaining(Duration.zero), Duration.zero);
      expect(PlaybackInfo.empty.upcoming, isEmpty);
    });
  });
}
