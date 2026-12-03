import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/usecases/scan_library.dart';

import '../../helpers/fake_settings_repository.dart';
import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late FakeAudioScanner scanner;
  late FakeMetadataExtractor extractor;
  late FakeArtworkCache artworkCache;
  late FakeSettingsRepository settings;
  final scanDate = DateTime(2026, 12, 1, 9);

  ScanLibrary useCase({int batchSize = 2}) => ScanLibrary(
    library: library,
    scanner: scanner,
    extractor: extractor,
    artworkCache: artworkCache,
    settings: settings,
    clock: () => scanDate,
    batchSize: batchSize,
  );

  Future<ScanReport> run(ScanMode mode, {int batchSize = 2}) async {
    final last = await useCase(batchSize: batchSize)(mode).last;
    return (last as ScanCompleted).report;
  }

  Future<List<String>> indexedPaths() async =>
      (await library.indexedFiles()).keys.toList()..sort();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepositoryImpl(db.libraryDao);
    scanner = FakeAudioScanner([
      stamp('/music/a.mp3'),
      stamp('/music/b.mp3'),
      stamp('/music/c.mp3'),
    ]);
    extractor = FakeMetadataExtractor();
    artworkCache = FakeArtworkCache();
    settings = FakeSettingsRepository();
  });

  tearDown(() async {
    await db.close();
    await settings.dispose();
  });

  test('premier scan : indexe les fichiers et expose la progression', () async {
    final events = await useCase()(ScanMode.incremental).toList();

    expect(events.whereType<ScanRunning>(), const [
      ScanRunning(ScanPhase.listing),
      ScanRunning(ScanPhase.reading, total: 3),
      ScanRunning(ScanPhase.reading, processed: 2, total: 3),
      ScanRunning(ScanPhase.reading, processed: 3, total: 3),
      ScanRunning(ScanPhase.finishing),
    ]);
    final report = (events.last as ScanCompleted).report;
    expect(report.mode, ScanMode.incremental);
    expect(report.added, 3);
    expect(report.updated, 0);
    expect(await indexedPaths(), [
      '/music/a.mp3',
      '/music/b.mp3',
      '/music/c.mp3',
    ]);
    expect(
      await settings.read(SettingKeys.libraryLastScanAt),
      scanDate.millisecondsSinceEpoch.toString(),
    );
  });

  test('scans successifs : aucun doublon, aucun fichier relu', () async {
    await run(ScanMode.incremental);
    final second = await run(ScanMode.incremental);

    expect(second.added, 0);
    expect(second.updated, 0);
    expect(extractor.extractedCount, 3);
    expect(await indexedPaths(), hasLength(3));
  });

  test('un chemin listé deux fois n’est indexé qu’une fois', () async {
    scanner.files.add(stamp('/music/a.mp3'));

    final report = await run(ScanMode.incremental);

    expect(report.added, 3);
    expect(await indexedPaths(), hasLength(3));
  });

  test('ajout et modification détectés par le scan incrémental', () async {
    await run(ScanMode.incremental);
    scanner.files
      ..[0] = stamp('/music/a.mp3', size: 2000)
      ..add(stamp('/music/d.mp3'));
    extractor.byPath['/music/a.mp3'] = buildMetadata(
      '/music/a.mp3',
      title: 'Nouveau titre',
      fileSize: 2000,
    );

    final report = await run(ScanMode.incremental);

    expect(report.added, 1);
    expect(report.updated, 1);
    final tracks = await library
        .watchTracks(const LibrarySort(TrackSortField.title))
        .first;
    expect(tracks.map((track) => track.title), contains('Nouveau titre'));
    expect(tracks, hasLength(4));
  });

  test(
    'fichier disparu : marqué indisponible, supprimé après un scan complet',
    () async {
      await run(ScanMode.incremental);
      scanner.files.removeAt(0);

      final incremental = await run(ScanMode.incremental);
      expect(incremental.markedUnavailable, 1);
      expect(incremental.removed, 0);
      expect(
        (await library.indexedFiles())['/music/a.mp3']!.isAvailable,
        isFalse,
      );

      final again = await run(ScanMode.incremental);
      expect(again.markedUnavailable, 0);

      final full = await run(ScanMode.full);
      expect(full.removed, 1);
      expect(await indexedPaths(), ['/music/b.mp3', '/music/c.mp3']);
    },
  );

  test(
    'un scan complet ne supprime pas un fichier tout juste disparu',
    () async {
      await run(ScanMode.incremental);
      scanner.files.removeAt(0);

      final full = await run(ScanMode.full);

      expect(full.markedUnavailable, 1);
      expect(full.removed, 0);
      expect(await indexedPaths(), hasLength(3));
    },
  );

  test('le scan complet relit tous les fichiers', () async {
    await run(ScanMode.incremental);

    final full = await run(ScanMode.full);

    expect(full.updated, 3);
    expect(extractor.extractedCount, 6);
  });

  test('un fichier réapparu redevient disponible', () async {
    await run(ScanMode.incremental);
    final removed = scanner.files.removeAt(0);
    await run(ScanMode.incremental);
    scanner.files.add(removed);

    final report = await run(ScanMode.incremental);

    expect(report.updated, 1);
    expect((await library.indexedFiles())['/music/a.mp3']!.isAvailable, isTrue);
  });

  test(
    'les fichiers de moins de 30 secondes sont ignorés par défaut',
    () async {
      extractor.byPath['/music/a.mp3'] = buildMetadata(
        '/music/a.mp3',
        duration: const Duration(seconds: 29),
      );
      extractor.byPath['/music/b.mp3'] = buildMetadata(
        '/music/b.mp3',
        duration: const Duration(seconds: 30),
      );

      final report = await run(ScanMode.incremental);

      expect(report.skippedTooShort, 1);
      expect(await indexedPaths(), ['/music/b.mp3', '/music/c.mp3']);
    },
  );

  test('le seuil de durée est lu dans les paramètres', () async {
    await settings.write(SettingKeys.libraryMinDurationSeconds, '10');
    extractor.byPath['/music/a.mp3'] = buildMetadata(
      '/music/a.mp3',
      duration: const Duration(seconds: 15),
    );

    final report = await run(ScanMode.incremental);

    expect(report.skippedTooShort, 0);
    expect(await indexedPaths(), hasLength(3));
  });

  test('un morceau indexé devenu trop court est retiré', () async {
    await run(ScanMode.incremental);
    scanner.files[0] = stamp('/music/a.mp3', size: 10);
    extractor.byPath['/music/a.mp3'] = buildMetadata(
      '/music/a.mp3',
      duration: const Duration(seconds: 5),
    );

    final report = await run(ScanMode.incremental);

    expect(report.removed, 1);
    expect(await indexedPaths(), ['/music/b.mp3', '/music/c.mp3']);
  });

  test('sans durée minimale, les fichiers courts sont indexés', () async {
    await settings.write(SettingKeys.libraryMinDurationSeconds, '0');
    extractor.byPath['/music/a.mp3'] = buildMetadata(
      '/music/a.mp3',
      duration: const Duration(seconds: 2),
    );

    final report = await run(ScanMode.incremental);

    expect(report.skippedTooShort, 0);
    expect(await indexedPaths(), hasLength(3));
  });

  group('dossiers exclus', () {
    Future<void> exclude(String folder) => settings.write(
      SettingKeys.libraryExcludedFolders,
      ExcludedFolders.none.add(folder).toStorageValue(),
    );

    test('les fichiers d’un dossier exclu ne sont pas lus', () async {
      scanner.files.add(stamp('/voice/note.opus'));
      scanner.files.add(stamp('/voice/2026/old.opus'));
      await exclude('/voice');

      final report = await run(ScanMode.incremental);

      expect(report.added, 3);
      expect(await indexedPaths(), [
        '/music/a.mp3',
        '/music/b.mp3',
        '/music/c.mp3',
      ]);
      expect(
        extractor.requests.expand((batch) => batch).map((file) => file.path),
        isNot(contains(startsWith('/voice'))),
      );
    });

    test(
      'exclure un dossier déjà indexé le retire ; l’inclure le réindexe',
      () async {
        scanner.files.add(stamp('/voice/note.opus'));
        await run(ScanMode.incremental);
        expect(await indexedPaths(), contains('/voice/note.opus'));

        await exclude('/voice');
        final report = await run(ScanMode.incremental);
        expect(report.removed, 1);
        expect(report.markedUnavailable, 0);
        expect(await indexedPaths(), isNot(contains('/voice/note.opus')));

        await settings.write(
          SettingKeys.libraryExcludedFolders,
          ExcludedFolders.none.toStorageValue(),
        );
        expect((await run(ScanMode.incremental)).added, 1);
        expect(await indexedPaths(), contains('/voice/note.opus'));
      },
    );
  });

  test('un fichier illisible est compté sans interrompre le scan', () async {
    extractor.failing.add('/music/b.mp3');

    final report = await run(ScanMode.incremental);

    expect(report.failed, 1);
    expect(await indexedPaths(), ['/music/a.mp3', '/music/c.mp3']);
  });

  test('scan interrompu : reprise sans doublon ni perte', () async {
    scanner.files.addAll([stamp('/music/d.mp3'), stamp('/music/e.mp3')]);

    await for (final event in useCase()(ScanMode.incremental)) {
      if (event case ScanRunning(processed: 2)) {
        break;
      }
    }
    expect(await indexedPaths(), hasLength(2));

    final resumed = await run(ScanMode.incremental);

    expect(resumed.added, 3);
    expect(await indexedPaths(), hasLength(5));
  });

  test('les pochettes évincées du cache sont retirées des albums', () async {
    extractor.byPath['/music/a.mp3'] = buildMetadata(
      '/music/a.mp3',
      artworkPath: '/cache/a.jpg',
    );
    artworkCache.evict.add('/cache/a.jpg');

    await run(ScanMode.incremental);

    expect(artworkCache.lastReferenced, {'/cache/a.jpg'});
    expect(await library.artworkPaths(), isEmpty);
  });

  test('une erreur du scanner est émise en Failure', () async {
    scanner.error = const StorageFailure('parcours impossible');

    expect(
      useCase()(ScanMode.incremental).last,
      throwsA(isA<StorageFailure>()),
    );
  });

  group('doublons logiques', () {
    void sameSong(String path) => extractor.byPath[path] = buildMetadata(
      path,
      title: 'Get Lucky',
      artist: 'Daft Punk',
      duration: const Duration(minutes: 6, milliseconds: 200),
    );

    test('un seul fichier indexé, les autres ignorés', () async {
      scanner.files.addAll([stamp('/music/copie/a.flac')]);
      sameSong('/music/a.mp3');
      sameSong('/music/copie/a.flac');

      final report = await run(ScanMode.incremental);

      expect(report.skippedDuplicates, 1);
      expect(await indexedPaths(), [
        '/music/a.mp3',
        '/music/b.mp3',
        '/music/c.mp3',
      ]);
    });

    test('un doublon déjà en base est retiré au scan suivant', () async {
      await library.saveTracks([
        buildMetadata('/music/a.mp3', title: 'Get Lucky', artist: 'Daft Punk'),
        buildMetadata('/music/b.mp3', title: 'Get Lucky', artist: 'Daft Punk'),
      ]);

      final report = await run(ScanMode.incremental);

      expect(report.removed, 1);
      expect(await indexedPaths(), ['/music/a.mp3', '/music/c.mp3']);
    });

    test(
      'si le fichier conservé disparaît, l’autre version le remplace',
      () async {
        scanner.files.add(stamp('/music/copie/a.flac'));
        sameSong('/music/a.mp3');
        sameSong('/music/copie/a.flac');
        await run(ScanMode.incremental);

        scanner.files.removeWhere((file) => file.path == '/music/a.mp3');
        await run(ScanMode.incremental);
        final report = await run(ScanMode.full);

        expect(report.skippedDuplicates, 0);
        expect(await indexedPaths(), [
          '/music/b.mp3',
          '/music/c.mp3',
          '/music/copie/a.flac',
        ]);
      },
    );
  });

  test(
    '10 000 morceaux indexés en moins de 60 secondes (hors lecture disque)',
    () async {
      scanner.files = [
        for (var index = 0; index < 10000; index++)
          stamp('/music/artist${index % 300}/track$index.mp3'),
      ];
      for (final file in scanner.files) {
        final index = int.parse(file.path.split('track').last.split('.').first);
        extractor.byPath[file.path] = buildMetadata(
          file.path,
          title: 'Morceau $index',
          artist: 'Artiste ${index % 300}',
          album: 'Album ${index % 900}',
        );
      }
      final stopwatch = Stopwatch()..start();

      final report = await run(ScanMode.incremental, batchSize: 200);

      stopwatch.stop();
      expect(report.added, 10000);
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 60)));
      expect(await indexedPaths(), hasLength(10000));
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
