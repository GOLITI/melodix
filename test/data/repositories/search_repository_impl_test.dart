import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/search_dao.dart';
import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/search_repository_impl.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/track_filter.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/library_fakes.dart';

void main() {
  late AppDatabase db;
  late LibraryRepositoryImpl library;
  late SearchRepositoryImpl search;
  var now = DateTime(2026, 12, 1, 10);

  setUp(() {
    now = DateTime(2026, 12, 1, 10);
    db = AppDatabase(NativeDatabase.memory());
    library = LibraryRepositoryImpl(db.libraryDao, clock: () => now);
    search = SearchRepositoryImpl(db.searchDao, clock: () => now);
  });
  tearDown(() => db.close());

  Future<void> seed() => library.saveTracks([
    buildMetadata(
      '/m/rock/ete.mp3',
      title: 'Été indien',
      artist: 'Joe Dassin',
      album: 'Les Champs-Élysées',
      genre: 'Chanson',
      year: 1975,
    ),
    buildMetadata(
      '/m/rock/get.mp3',
      title: 'Get Lucky',
      artist: 'Daft Punk',
      album: 'Random Access Memories',
      genre: 'Electro',
      year: 2013,
      duration: const Duration(minutes: 6, seconds: 9),
    ),
    buildMetadata(
      '/m/jazz_50%/so.mp3',
      title: 'So What',
      artist: 'Miles Davis',
      album: 'Kind of Blue',
      genre: 'Jazz',
      year: 1959,
      duration: const Duration(minutes: 2, seconds: 30),
    ),
  ]);

  List<String> titles(Iterable<dynamic> tracks) => [
    for (final track in tracks) (track as dynamic).title as String,
  ];

  group('recherche', () {
    test('« ete » retrouve « Été » ; préfixes et mots combinés', () async {
      await seed();

      expect(titles((await search.search('ete')).tracks), ['Été indien']);
      expect(titles((await search.search('ÉTÉ IND')).tracks), ['Été indien']);
      expect(titles((await search.search('luc')).tracks), ['Get Lucky']);
      expect((await search.search('get blue')).isEmpty, isTrue);
      expect((await search.search('  ')).isEmpty, isTrue);
    });

    test('albums et artistes trouvés par leur colonne', () async {
      await seed();

      final byArtist = await search.search('daft');
      expect(byArtist.artists.map((artist) => artist.name), ['Daft Punk']);
      expect(byArtist.albums, isEmpty);
      expect(titles(byArtist.tracks), ['Get Lucky']);

      final byAlbum = await search.search('elysees');
      expect(byAlbum.albums.map((album) => album.title), [
        'Les Champs-Élysées',
      ]);
      expect(byAlbum.artists, isEmpty);
    });

    test('saisies piégées : jamais d’erreur SQL', () async {
      await seed();

      for (final input in ['"', 'a" OR "b', 'NEAR(', '*', "'; DROP", '-x']) {
        await expectLater(search.search(input), completes, reason: input);
      }
    });

    test('morceaux masqués exclus, filtres appliqués aux morceaux', () async {
      await seed();
      await (db.update(db.tracks)..where((row) => row.title.equals('So What')))
          .write(const TracksCompanion(isHidden: Value(true)));

      expect((await search.search('so what')).isEmpty, isTrue);
      expect(titles((await search.search('d')).tracks), hasLength(2));
      final filtered = await search.search(
        'd',
        filter: const TrackFilter(genres: {'Electro'}),
      );
      expect(titles(filtered.tracks), ['Get Lucky']);
    });

    test('10 000 morceaux : réponse en moins de 200 ms', () async {
      await library.saveTracks([
        for (var i = 0; i < 10000; i++)
          buildMetadata(
            '/m/${i ~/ 100}/$i.mp3',
            title: 'Morceau $i ${i.isEven ? 'été' : 'hiver'}',
            artist: 'Artiste ${i % 300}',
            album: 'Album ${i % 900}',
          ),
      ]);
      await search.search('ete'); // Préchauffage du cache SQLite.

      final watch = Stopwatch()..start();
      final results = await search.search('ete morceau');
      watch.stop();

      expect(results.tracks, hasLength(SearchDao.trackLimit));
      expect(watch.elapsedMilliseconds, lessThan(200));
    });
  });

  group('historique', () {
    test('ajout, doublon remonté, saisie nettoyée et vide ignorée', () async {
      await search.record('daft');
      now = DateTime(2026, 12, 2);
      await search.record('  miles   davis ');
      now = DateTime(2026, 12, 3);
      await search.record('daft');
      await search.record('   ');

      expect(await search.watchHistory().first, ['daft', 'miles davis']);

      await search.deleteHistoryEntry('daft');
      expect(await search.watchHistory().first, ['miles davis']);
      await search.clearHistory();
      expect(await search.watchHistory().first, isEmpty);
    });

    test('limité aux 20 plus récentes, requêtes longues tronquées', () async {
      for (var i = 0; i < 25; i++) {
        now = DateTime(2026, 12, 1, 0, i);
        await search.record('q$i');
      }
      await search.record('x' * 300);

      final history = await search.watchHistory().first;
      expect(history, hasLength(SearchDao.historyLimit));
      expect(history.first, 'x' * SearchRepositoryImpl.maxQueryLength);
      expect(history, isNot(contains('q5')));
    });
  });

  group('filtres des morceaux', () {
    Future<List<String>> filtered(TrackFilter filter) async => titles(
      await library
          .watchTracks(const LibrarySort(TrackSortField.title), filter: filter)
          .first,
    );

    test('genre, durée et dossier, seuls ou combinés', () async {
      await seed();

      expect(await filtered(const TrackFilter(genres: {'Jazz'})), ['So What']);
      expect(await filtered(const TrackFilter(duration: DurationRange.short)), [
        'So What',
      ]);
      expect(
        await filtered(const TrackFilter(duration: DurationRange.medium)),
        ['Été indien'],
      );
      expect(await filtered(const TrackFilter(duration: DurationRange.long)), [
        'Get Lucky',
      ]);
      expect(await filtered(const TrackFilter(folders: {'/m/rock'})), [
        'Été indien',
        'Get Lucky',
      ]);
      expect(
        await filtered(
          const TrackFilter(folders: {'/m/rock'}, genres: {'Electro'}),
        ),
        ['Get Lucky'],
      );
    });

    test('dossier avec % et _ : jokers échappés', () async {
      await seed();

      expect(await filtered(const TrackFilter(folders: {'/m/jazz_50%'})), [
        'So What',
      ]);
      expect(await filtered(const TrackFilter(folders: {'/m/jazz'})), isEmpty);
      expect(await filtered(const TrackFilter(folders: {'/m/%'})), isEmpty);
    });

    test('favoris uniquement', () async {
      await seed();
      final favorites = FavoritesRepositoryImpl(db.favoritesDao);
      final all = await library
          .watchTracks(const LibrarySort(TrackSortField.title))
          .first;
      await favorites.setFavorite(
        all.firstWhere((track) => track.title == 'So What').id,
        isFavorite: true,
      );

      expect(await filtered(const TrackFilter(favoritesOnly: true)), [
        'So What',
      ]);
    });

    test('options : genres et dossiers présents', () async {
      await seed();

      final options = await library.watchFilterOptions().first;
      expect(options.genres, ['Chanson', 'Electro', 'Jazz']);
      expect(options.folders, ['/m/jazz_50%', '/m/rock']);
    });
  });

  test('une erreur SQLite devient une DatabaseFailure', () async {
    registerFallbackValue(TrackFilter.none);
    final dao = _MockSearchDao();
    final failing = SearchRepositoryImpl(dao);
    final error = SqliteException(extendedResultCode: 1, message: 'boom');
    when(() => dao.search(any(), filter: any(named: 'filter')))
        .thenThrow(error);
    when(dao.watchHistory).thenAnswer((_) => Stream.error(error));

    await expectLater(failing.search('x'), throwsA(isA<DatabaseFailure>()));
    await expectLater(
      failing.watchHistory(),
      emitsError(isA<DatabaseFailure>()),
    );
  });
}

class _MockSearchDao extends Mock implements SearchDao {}
