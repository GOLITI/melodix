import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/playlist_dao.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late PlaylistRepositoryImpl playlists;
  var now = DateTime(2026, 12, 1, 10);

  void open(AppDatabase database) {
    db = database;
    library = LibraryRepositoryImpl(db.libraryDao, clock: () => now);
    playlists = PlaylistRepositoryImpl(db.playlistDao, clock: () => now);
  }

  setUp(() {
    now = DateTime(2026, 12, 1, 10);
    open(AppDatabase(NativeDatabase.memory()));
  });
  tearDown(() => db.close());

  /// Indexe les fichiers (titres = noms) et retourne les identifiants.
  Future<Map<String, int>> index(List<String> names) async {
    await library.saveTracks([
      for (final name in names)
        buildMetadata('/m/$name.mp3', title: name, album: 'Album $name'),
    ]);
    final tracks = await library
        .watchTracks(const LibrarySort(TrackSortField.title))
        .first;
    return {for (final track in tracks) track.title: track.id};
  }

  Future<List<String>> titles(int playlistId) async => [
    for (final entry in await playlists.watchEntries(playlistId).first)
      entry.track.title,
  ];

  test('création, renommage, suppression ; playlists par nom', () async {
    final b = await playlists.create('b');
    final a = await playlists.create('A');
    await playlists.create('a');

    expect((await playlists.watchPlaylists().first).map((p) => p.name), [
      'A',
      'a',
      'b',
    ]);

    now = DateTime(2026, 12, 2);
    await playlists.rename(b, 'Zen');
    final renamed = await playlists.watchPlaylist(b).first;
    expect(renamed!.name, 'Zen');
    expect(renamed.updatedAt, now);

    await playlists.delete(a);
    expect(await playlists.watchPlaylist(a).first, isNull);
  });

  test('ajout à la fin, agrégats et mosaïque', () async {
    final ids = await index(['t1', 't2', 't3', 't4', 't5']);
    final id = await playlists.create('Mix');

    await playlists.addTracks(id, [ids['t3']!, ids['t1']!]);
    await playlists.addTracks(id, [ids['t2']!, ids['t4']!, ids['t5']!]);

    expect(await titles(id), ['t3', 't1', 't2', 't4', 't5']);
    final playlist = (await playlists.watchPlaylist(id).first)!;
    expect(playlist.trackCount, 5);
    expect(playlist.totalDuration, const Duration(minutes: 15));
    expect(playlist.artworkPaths, hasLength(Playlist.mosaicSize));
    expect(await playlists.presentTrackIds(id, [ids['t1']!, 999]), {ids['t1']});
  });

  test(
    'un même morceau peut figurer deux fois ; retrait par position',
    () async {
      final ids = await index(['t1', 't2']);
      final id = await playlists.create('Mix');
      await playlists.addTracks(id, [ids['t1']!, ids['t2']!, ids['t1']!]);

      final entries = await playlists.watchEntries(id).first;
      await playlists.removeEntry(id, entries.last.position);

      expect(await titles(id), ['t1', 't2']);
    },
  );

  test(
    'un morceau retiré de la bibliothèque disparaît des playlists',
    () async {
      final ids = await index(['t1', 't2']);
      final id = await playlists.create('Mix');
      await playlists.addTracks(id, [ids['t1']!, ids['t2']!]);

      await library.deleteTracks(['/m/t1.mp3']);

      expect(await titles(id), ['t2']);
      expect((await playlists.watchPlaylist(id).first)!.trackCount, 1);
    },
  );

  test('ordre incohérent refusé', () async {
    final ids = await index(['t1', 't2']);
    final id = await playlists.create('Mix');
    await playlists.addTracks(id, [ids['t1']!, ids['t2']!]);

    await expectLater(
      playlists.reorder(id, [0, 0]),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      playlists.reorder(id, [0]),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await titles(id), ['t1', 't2']);
  });

  test('« Récemment ajoutés » : les derniers indexés d’abord', () async {
    await index(['ancien']);
    now = DateTime(2026, 12, 5);
    await index(['nouveau']);

    final recent = await playlists.watchRecentlyAdded().first;
    expect(recent.map((track) => track.title), ['nouveau', 'ancien']);
    final limited = await playlists.watchRecentlyAdded(limit: 1).first;
    expect(limited.single.title, 'nouveau');
  });

  test('500 morceaux : réorganisation conservée après redémarrage', () async {
    final directory = await Directory.systemTemp.createTemp('melodix_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/melodix.sqlite');
    await db.close();
    open(AppDatabase(NativeDatabase(file)));

    final names = [
      for (var i = 0; i < 500; i++) 'm${i.toString().padLeft(3, '0')}',
    ];
    final ids = await index(names);
    final id = await playlists.create('Grande');
    await playlists.addTracks(id, [for (final name in names) ids[name]!]);

    final entries = await playlists.watchEntries(id).first;
    final reordered = [
      entries.last.position,
      for (final entry in entries.take(499)) entry.position,
    ];
    await playlists.reorder(id, reordered);
    await db.close();

    open(AppDatabase(NativeDatabase(file)));
    // Fermée avant la suppression du dossier (ordre inverse des tearDown).
    addTearDown(() => db.close());
    final reopened = await titles(id);
    expect(reopened.first, 'm499');
    expect(reopened[1], 'm000');
    expect(reopened, hasLength(500));
    final positions = [
      for (final entry in await playlists.watchEntries(id).first)
        entry.position,
    ];
    expect(positions, List.generate(500, (index) => index));
  });

  group('erreurs', () {
    late _MockPlaylistDao dao;
    late PlaylistRepositoryImpl failing;
    final sqliteError = SqliteException(
      extendedResultCode: 13,
      message: 'database or disk is full',
    );

    setUp(() {
      dao = _MockPlaylistDao();
      failing = PlaylistRepositoryImpl(dao);
      registerFallbackValue(DateTime(2026));
    });

    test('une écriture en échec devient une DatabaseFailure', () async {
      when(() => dao.create(any(), any())).thenThrow(sqliteError);

      await expectLater(failing.create('x'), throwsA(isA<DatabaseFailure>()));
    });

    test('une erreur de flux devient une DatabaseFailure', () async {
      when(() => dao.watchPlaylists())
          .thenAnswer((_) => Stream<List<Playlist>>.error(sqliteError));
      when(() => dao.watchEntries(any()))
          .thenAnswer((_) => Stream<List<PlaylistEntry>>.error(sqliteError));
      when(() => dao.watchRecentlyAdded(any()))
          .thenAnswer((_) => Stream<List<Track>>.error(sqliteError));

      await expectLater(
        failing.watchPlaylists(),
        emitsError(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.watchEntries(1),
        emitsError(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.watchRecentlyAdded(),
        emitsError(isA<DatabaseFailure>()),
      );
    });
  });
}

class _MockPlaylistDao extends Mock implements PlaylistDao {}
