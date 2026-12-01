import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/library_dao.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl repository;
  var now = DateTime(2026, 12, 1, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 1, 10);
    repository = LibraryRepositoryImpl(db.libraryDao, clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<Track>> tracks([
    LibrarySort<TrackSortField> sort = const LibrarySort(TrackSortField.title),
  ]) => repository.watchTracks(sort).first;

  group('écriture', () {
    test('crée morceau, artiste et album avec les valeurs de repli', () async {
      await repository.saveTracks([
        buildMetadata('/m/a.mp3', title: 'Été', artist: '', album: ''),
      ]);

      final [track] = await tracks();
      expect(track.title, 'Été');
      expect(track.artistName, isEmpty);
      expect(track.albumTitle, isEmpty);
      expect(track.dateAdded, now);
      expect(track.isAvailable, isTrue);
      expect(track.bitrateKbps, 320);
      expect(track.format, 'MP3');
    });

    test('même chemin : mise à jour, jamais de doublon', () async {
      await repository.saveTracks([buildMetadata('/m/a.mp3', title: 'V1')]);
      final added = now;
      now = DateTime(2026, 12, 2);

      await repository.saveTracks([buildMetadata('/m/a.mp3', title: 'V2')]);

      final all = await tracks();
      expect(all, hasLength(1));
      expect(all.single.title, 'V2');
      expect(all.single.dateAdded, added);
    });

    test('artiste de l’album distinct de l’artiste du morceau', () async {
      await repository.saveTracks([
        buildMetadata('/m/a.mp3', artist: 'Invité', albumArtist: 'Groupe'),
        buildMetadata('/m/b.mp3', artist: 'Groupe'),
      ]);

      final albums = await repository
          .watchAlbums(const LibrarySort(AlbumSortField.title))
          .first;
      expect(albums.single.artistName, 'Groupe');
      expect(albums.single.trackCount, 2);
      final artists = await repository
          .watchArtists(const LibrarySort(ArtistSortField.name))
          .first;
      expect(artists.map((artist) => artist.name), ['Groupe', 'Invité']);
    });

    test('complète pochette et année d’un album existant', () async {
      await repository.saveTracks([buildMetadata('/m/a.mp3')]);
      await repository.saveTracks([
        buildMetadata('/m/b.mp3', year: 2013, artworkPath: '/cache/1.jpg'),
      ]);

      final album =
          (await repository
                  .watchAlbums(const LibrarySort(AlbumSortField.title))
                  .first)
              .single;
      expect(album.year, 2013);
      expect(album.artworkPath, '/cache/1.jpg');
      expect((await tracks()).first.artworkPath, '/cache/1.jpg');
      expect(await repository.artworkPaths(), {'/cache/1.jpg'});
    });

    test(
      'indexedFiles renvoie chemin, taille, date et disponibilité',
      () async {
        final modified = DateTime(2026, 1, 2, 3, 4, 5);
        await repository.saveTracks([
          buildMetadata('/m/a.mp3', fileSize: 42, modified: modified),
        ]);

        final indexed = await repository.indexedFiles();

        expect(
          indexed['/m/a.mp3']!.stamp,
          stamp('/m/a.mp3', size: 42, modified: modified),
        );
        expect(indexed['/m/a.mp3']!.isAvailable, isTrue);
      },
    );

    test(
      'indisponibilité puis suppression avec nettoyage des orphelins',
      () async {
        await repository.saveTracks([
          buildMetadata('/m/a.mp3', artist: 'Seul', album: 'Unique'),
          buildMetadata('/m/b.mp3'),
        ]);

        await repository.markUnavailable(['/m/a.mp3']);
        final summary = await repository.watchSummary().first;
        expect(summary.trackCount, 2);
        expect(summary.unavailableCount, 1);

        expect(
          await repository.deleteTracks(['/m/a.mp3', '/m/inconnu.mp3']),
          1,
        );
        expect(await repository.deleteTracks([]), 0);

        expect(await tracks(), hasLength(1));
        final artists = await db.select(db.artists).get();
        final albums = await db.select(db.albums).get();
        expect(artists.map((row) => row.name), ['Artiste']);
        expect(albums.map((row) => row.title), ['Album']);
      },
    );

    test('clearArtwork retire la pochette des albums concernés', () async {
      await repository.saveTracks([
        buildMetadata('/m/a.mp3', artworkPath: '/cache/1.jpg'),
      ]);

      await repository.clearArtwork(['/cache/1.jpg']);

      expect(await repository.artworkPaths(), isEmpty);
    });
  });

  group('lecture', () {
    setUp(() async {
      now = DateTime(2026);
      await repository.saveTracks([
        buildMetadata(
          '/m/1.mp3',
          title: 'Bravo',
          artist: 'Zed',
          album: 'Alpha',
          duration: const Duration(minutes: 5),
          trackNumber: 2,
          year: 2001,
        ),
      ]);
      now = DateTime(2026, 1, 2);
      await repository.saveTracks([
        buildMetadata(
          '/m/2.mp3',
          title: 'alpha',
          artist: 'Émile',
          album: 'Zoulou',
          duration: const Duration(minutes: 2),
          year: 1999,
        ),
        buildMetadata(
          '/m/3.mp3',
          title: 'Charlie',
          artist: 'Zed',
          album: 'Alpha',
          duration: const Duration(minutes: 4),
          trackNumber: 1,
        ),
      ]);
    });

    Future<List<String>> titles(
      TrackSortField field, {
      bool asc = true,
    }) async =>
        (await tracks(LibrarySort(field, ascending: asc)))
            .map((track) => track.title)
            .toList();

    test('tri des morceaux selon chaque critère et chaque sens', () async {
      expect(await titles(TrackSortField.title), ['alpha', 'Bravo', 'Charlie']);
      expect(await titles(TrackSortField.title, asc: false), [
        'Charlie',
        'Bravo',
        'alpha',
      ]);
      expect(await titles(TrackSortField.artist), [
        'alpha',
        'Charlie',
        'Bravo',
      ]);
      expect(await titles(TrackSortField.album), ['Charlie', 'Bravo', 'alpha']);
      expect(await titles(TrackSortField.dateAdded, asc: false), [
        'alpha',
        'Charlie',
        'Bravo',
      ]);
      expect(await titles(TrackSortField.duration), [
        'alpha',
        'Charlie',
        'Bravo',
      ]);
    });

    test('tri des albums et des artistes', () async {
      Future<List<String>> albums(
        AlbumSortField field, {
        bool asc = true,
      }) async =>
          (await repository
                  .watchAlbums(LibrarySort(field, ascending: asc))
                  .first)
              .map((album) => album.title)
              .toList();

      expect(await albums(AlbumSortField.title), ['Alpha', 'Zoulou']);
      expect(await albums(AlbumSortField.artist), ['Zoulou', 'Alpha']);
      expect(await albums(AlbumSortField.year, asc: false), [
        'Alpha',
        'Zoulou',
      ]);

      final byCount = await repository
          .watchArtists(
            const LibrarySort(ArtistSortField.trackCount, ascending: false),
          )
          .first;
      expect(byCount.map((artist) => artist.name), ['Zed', 'Émile']);
      expect(byCount.first.trackCount, 2);
      expect(byCount.first.albumCount, 1);
    });

    test('détail d’album : agrégats et pistes dans l’ordre', () async {
      final album =
          (await repository
                  .watchAlbums(const LibrarySort(AlbumSortField.title))
                  .first)
              .first;

      final detail = await repository.watchAlbum(album.id).first;
      final albumTracks = await repository.watchAlbumTracks(album.id).first;

      expect(detail!.trackCount, 2);
      expect(detail.totalDuration, const Duration(minutes: 9));
      expect(albumTracks.map((track) => track.title), ['Charlie', 'Bravo']);
      expect(await repository.watchAlbum(999).first, isNull);
    });

    test('détail d’artiste : albums et morceaux', () async {
      final zed =
          (await repository
                  .watchArtists(const LibrarySort(ArtistSortField.name))
                  .first)
              .last;

      expect((await repository.watchArtist(zed.id).first)!.name, 'Zed');
      expect(
        (await repository.watchArtistAlbums(zed.id).first).map((a) => a.title),
        ['Alpha'],
      );
      expect(
        (await repository.watchArtistTracks(zed.id).first).map((t) => t.title),
        ['Bravo', 'Charlie'],
      );
      expect(await repository.watchArtist(999).first, isNull);
    });

    test('résumé de la bibliothèque', () async {
      final summary = await repository.watchSummary().first;

      expect(summary.trackCount, 3);
      expect(summary.unavailableCount, 0);
    });
  });

  group('doublons logiques', () {
    test('même titre, artiste et durée à la seconde près', () async {
      await repository.saveTracks([
        buildMetadata(
          '/m/a.mp3',
          title: 'Été',
          duration: const Duration(milliseconds: 180400),
        ),
        buildMetadata(
          '/m/copie/a.flac',
          title: 'ete',
          duration: const Duration(milliseconds: 179600),
        ),
        buildMetadata('/m/b.mp3', title: 'Été', artist: 'Autre'),
        buildMetadata(
          '/m/c.mp3',
          title: 'Été',
          duration: const Duration(minutes: 4),
        ),
      ]);

      final groups = await repository.watchDuplicates().first;

      expect(groups, hasLength(1));
      expect(groups.single.tracks.map((track) => track.filePath), [
        '/m/a.mp3',
        '/m/copie/a.flac',
      ]);
      expect(groups.single.first.title, 'Été');
    });

    test('aucun doublon : liste vide', () async {
      await repository.saveTracks([buildMetadata('/m/a.mp3')]);

      expect(await repository.watchDuplicates().first, isEmpty);
    });
  });

  group('erreurs', () {
    late _MockLibraryDao dao;
    late LibraryRepositoryImpl failing;
    final sqliteError = SqliteException(
      extendedResultCode: 13,
      message: 'database or disk is full',
    );

    setUpAll(() {
      registerFallbackValue(const LibrarySort(TrackSortField.title));
    });

    setUp(() {
      dao = _MockLibraryDao();
      failing = LibraryRepositoryImpl(dao);
    });

    test('une exception SQLite devient une DatabaseFailure', () async {
      when(() => dao.indexedFiles()).thenThrow(sqliteError);
      when(() => dao.saveTracks(any(), now: any(named: 'now')))
          .thenThrow(sqliteError);

      await expectLater(
        failing.indexedFiles(),
        throwsA(isA<DatabaseFailure>()),
      );
      await expectLater(
        failing.saveTracks([]),
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('une erreur de flux devient une DatabaseFailure', () async {
      when(() => dao.watchTracks(any()))
          .thenAnswer((_) => Stream.error(sqliteError));

      await expectLater(
        failing.watchTracks(const LibrarySort(TrackSortField.title)),
        emitsError(isA<DatabaseFailure>()),
      );
    });
  });
}

class _MockLibraryDao extends Mock implements LibraryDao {}
