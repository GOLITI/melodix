import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/playback_dao.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/playback_session_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late PlaybackSessionRepositoryImpl repository;
  late List<Track> tracks;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepositoryImpl(db.libraryDao);
    repository = PlaybackSessionRepositoryImpl(db.playbackDao, db.settingsDao);
    await library.saveTracks([
      for (final name in ['a', 'b', 'c'])
        buildMetadata('/m/$name.mp3', title: name),
    ]);
    tracks = await library
        .watchTracks(const LibrarySort(TrackSortField.title))
        .first;
  });

  tearDown(() => db.close());

  test('aucune file enregistrée : pas de session', () async {
    expect(await repository.load(), isNull);
  });

  test('file et état enregistrés puis restaurés', () async {
    await repository.saveQueue([tracks[2], tracks[0], tracks[1]], [2, 0, 1]);
    await repository.saveState(
      currentIndex: 1,
      position: const Duration(seconds: 42),
      shuffle: true,
      repeatMode: PlaybackRepeat.one,
    );

    final session = await repository.load();

    expect(session!.tracks.map((track) => track.title), ['c', 'a', 'b']);
    expect(session.originalPositions, [2, 0, 1]);
    expect(session.currentIndex, 1);
    expect(session.position, const Duration(seconds: 42));
    expect(session.shuffle, isTrue);
    expect(session.repeatMode, PlaybackRepeat.one);
  });

  test('remplacer la file efface l’ancienne', () async {
    await repository.saveQueue(tracks, [0, 1, 2]);
    await repository.saveQueue([tracks.first], [0]);

    final session = await repository.load();

    expect(session!.tracks, hasLength(1));
    expect(session.currentIndex, isNull);
    expect(session.position, Duration.zero);
    expect(session.shuffle, isFalse);
    expect(session.repeatMode, PlaybackRepeat.off);
  });

  test('un morceau supprimé de la bibliothèque quitte la file', () async {
    await repository.saveQueue([tracks[2], tracks[0], tracks[1]], [2, 0, 1]);

    await library.deleteTracks(['/m/a.mp3']);
    final session = await repository.load();

    expect(session!.tracks.map((track) => track.title), ['c', 'b']);
    expect(session.originalPositions, [1, 0]);
  });

  test('une erreur SQLite devient une DatabaseFailure', () async {
    final dao = _MockPlaybackDao();
    when(dao.loadQueue).thenThrow(
      SqliteException(extendedResultCode: 10, message: 'disk I/O error'),
    );
    when(() => dao.replaceQueue(any(), any())).thenThrow(
      SqliteException(extendedResultCode: 10, message: 'disk I/O error'),
    );
    final failing = PlaybackSessionRepositoryImpl(dao, db.settingsDao);

    await expectLater(failing.load(), throwsA(isA<DatabaseFailure>()));
    await expectLater(
      failing.saveQueue(tracks, [0, 1, 2]),
      throwsA(isA<DatabaseFailure>()),
    );
  });
}

class _MockPlaybackDao extends Mock implements PlaybackDao {}
