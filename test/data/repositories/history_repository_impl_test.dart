import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/history_dao.dart';
import 'package:melodix/data/repositories/history_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late HistoryRepositoryImpl history;

  void open(QueryExecutor executor) {
    db = AppDatabase(executor);
    library = LibraryRepositoryImpl(db.libraryDao);
    history = HistoryRepositoryImpl(db.historyDao);
  }

  setUp(() => open(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// Indexe les fichiers et retourne les morceaux par chemin.
  Future<Map<String, Track>> index(List<String> paths) async {
    await library.saveTracks([
      for (final path in paths) buildMetadata(path, title: path),
    ]);
    final tracks = await library
        .watchTracks(const LibrarySort(TrackSortField.title))
        .first;
    return {for (final track in tracks) track.filePath: track};
  }

  Future<int> listen(Track track, DateTime at) => history.record(
    ListenRecord(
      trackId: track.id,
      playedAt: at,
      listened: const Duration(seconds: 30),
    ),
  );

  test('enregistrement, mise à jour et ordre antichronologique', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3']);
    final a = tracks['/m/a.mp3']!;
    final b = tracks['/m/b.mp3']!;

    final first = await listen(a, DateTime(2026, 12, 1, 9));
    await listen(b, DateTime(2026, 12, 2, 9));
    await history.updateListen(
      first,
      listened: const Duration(minutes: 3),
      completed: true,
    );

    final entries = await history.watchHistory().first;
    expect(entries.map((entry) => entry.track.id), [b.id, a.id]);
    expect(entries.last.listened, const Duration(minutes: 3));
    expect(entries.last.completed, isTrue);
    expect(entries.last.playedAt, DateTime(2026, 12, 1, 9));
    expect(entries.first.completed, isFalse);
  });

  test('suppression, restauration et vidage', () async {
    final a = (await index(['/m/a.mp3']))['/m/a.mp3']!;
    await listen(a, DateTime(2026, 12));
    await listen(a, DateTime(2026, 12, 2));
    final [latest, oldest] = await history.watchHistory().first;

    await history.deleteEntry(latest.id);
    expect((await history.watchHistory().first).map((e) => e.id), [oldest.id]);

    await history.restoreEntry(latest);
    await history.restoreEntry(latest);
    expect((await history.watchHistory().first).map((e) => e.id), [
      latest.id,
      oldest.id,
    ]);

    await history.clear();
    expect(await history.watchHistory().first, isEmpty);
  });

  test(
    '« Récemment écoutés » : morceaux distincts, dernière écoute en tête',
    () async {
      final tracks = await index(['/m/a.mp3', '/m/b.mp3', '/m/c.mp3']);
      final a = tracks['/m/a.mp3']!;
      final b = tracks['/m/b.mp3']!;
      final c = tracks['/m/c.mp3']!;
      await listen(a, DateTime(2026, 12));
      await listen(b, DateTime(2026, 12, 2));
      await listen(a, DateTime(2026, 12, 3));

      expect(
        (await history.watchRecentlyPlayed().first).map((track) => track.id),
        [a.id, b.id],
      );
      expect(await history.watchRecentlyPlayed(limit: 1).first, hasLength(1));
      expect(
        (await history.watchRecentlyPlayed().first).map((t) => t.id),
        isNot(contains(c.id)),
      );
    },
  );

  test('« Plus écoutés » : agrégat SQL, égalités départagées', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3', '/m/c.mp3']);
    final a = tracks['/m/a.mp3']!;
    final b = tracks['/m/b.mp3']!;
    final c = tracks['/m/c.mp3']!;
    await listen(a, DateTime(2026, 12));
    await listen(b, DateTime(2026, 12, 2));
    await listen(b, DateTime(2026, 12, 3));
    await listen(c, DateTime(2026, 12, 4));
    await listen(c, DateTime(2026, 12, 5));
    await listen(c, DateTime(2026, 12, 6));
    await listen(a, DateTime(2026, 12, 7));

    final counts = await history.watchMostPlayed().first;
    expect(counts.map((count) => (count.track.id, count.count)), [
      (c.id, 3),
      (a.id, 2),
      (b.id, 2),
    ]);
    expect(counts[1].lastPlayedAt, DateTime(2026, 12, 7));
  });

  test('morceaux masqués exclus des playlists, retirés en cascade', () async {
    final tracks = await index(['/m/a.mp3', '/m/b.mp3']);
    final a = tracks['/m/a.mp3']!;
    final b = tracks['/m/b.mp3']!;
    await listen(a, DateTime(2026, 12));
    await listen(b, DateTime(2026, 12, 2));

    await (db.update(db.tracks)..where((row) => row.id.equals(a.id))).write(
      const TracksCompanion(isHidden: Value(true)),
    );
    expect((await history.watchMostPlayed().first).map((c) => c.track.id), [
      b.id,
    ]);
    expect((await history.watchRecentlyPlayed().first).map((t) => t.id), [
      b.id,
    ]);

    await library.deleteTracks(['/m/b.mp3']);
    expect((await history.watchHistory().first).map((e) => e.track.id), [a.id]);
  });

  test('historique conservé après redémarrage', () async {
    await db.close();
    final dir = await Directory.systemTemp.createTemp('melodix_history');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/melodix.sqlite');

    open(NativeDatabase(file));
    final a = (await index(['/m/a.mp3']))['/m/a.mp3']!;
    await listen(a, DateTime(2026, 12, 1, 8));
    await db.close();

    open(NativeDatabase(file));
    addTearDown(() => db.close());
    final [entry] = await history.watchHistory().first;
    expect(entry.track.id, a.id);
    expect(entry.playedAt, DateTime(2026, 12, 1, 8));
  });

  group('erreurs', () {
    late _MockHistoryDao dao;
    late HistoryRepositoryImpl failing;
    final sqliteError = SqliteException(
      extendedResultCode: 13,
      message: 'database or disk is full',
    );

    setUp(() {
      dao = _MockHistoryDao();
      failing = HistoryRepositoryImpl(dao);
    });

    test('écritures en échec : DatabaseFailure', () async {
      when(() => dao.clear()).thenThrow(sqliteError);
      when(() => dao.deleteEntry(any())).thenThrow(sqliteError);

      await expectLater(failing.clear(), throwsA(isA<DatabaseFailure>()));
      await expectLater(
        failing.deleteEntry(1),
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('flux en échec : DatabaseFailure', () async {
      when(() => dao.watchHistory(any()))
          .thenAnswer((_) => Stream.error(sqliteError));
      when(() => dao.watchMostPlayed(any()))
          .thenAnswer((_) => Stream.error(sqliteError));

      await expectLater(
        failing.watchHistory(),
        emitsError(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.watchMostPlayed(),
        emitsError(isA<DatabaseFailure>()),
      );
    });
  });
}

class _MockHistoryDao extends Mock implements HistoryDao {}
