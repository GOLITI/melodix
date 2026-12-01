import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/data/database/app_database.dart';

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> insertArtist(String name, String normalized) => db
      .into(db.artists)
      .insert(ArtistsCompanion.insert(name: name, nameNormalized: normalized));

  Future<int> insertAlbum(String title, int artistId) => db
      .into(db.albums)
      .insert(AlbumsCompanion.insert(title: title, artistId: artistId));

  Future<int> insertTrack({
    required String title,
    required String titleNormalized,
    required int artistId,
    required int albumId,
    required String filePath,
    int durationMs = 180000,
  }) => db
      .into(db.tracks)
      .insert(
        TracksCompanion.insert(
          title: title,
          titleNormalized: titleNormalized,
          artistId: artistId,
          albumId: albumId,
          durationMs: durationMs,
          format: 'mp3',
          filePath: filePath,
          fileSize: 1024,
          dateAdded: now,
          dateModified: now,
        ),
      );

  Future<int> insertSampleTrack() async {
    final artistId = await insertArtist('Zaz', 'zaz');
    final albumId = await insertAlbum('Recto Verso', artistId);
    return insertTrack(
      title: 'Été',
      titleNormalized: 'ete',
      artistId: artistId,
      albumId: albumId,
      filePath: 'music/ete.mp3',
    );
  }

  Future<List<int>> searchFts(String query) async {
    final rows = await db
        .customSelect(
          'SELECT rowid FROM tracks_fts WHERE tracks_fts MATCH ?',
          variables: [Variable.withString(query)],
        )
        .get();
    return [for (final row in rows) row.read<int>('rowid')];
  }

  test('les clés étrangères sont activées', () async {
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.read<int>('foreign_keys'), 1);
  });

  test('tous les index de la section 7 existent', () async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(
      names,
      containsAll(<String>[
        'idx_tracks_title_normalized',
        'idx_tracks_album_id',
        'idx_tracks_artist_id',
        'idx_tracks_date_added',
        'idx_play_history_track_id',
        'idx_play_history_played_at',
      ]),
    );
  });

  group('contraintes', () {
    test('file_path est unique', () async {
      final trackId = await insertSampleTrack();
      final track = await (db.select(
        db.tracks,
      )..where((t) => t.id.equals(trackId))).getSingle();

      await expectLater(
        insertTrack(
          title: 'Doublon',
          titleNormalized: 'doublon',
          artistId: track.artistId,
          albumId: track.albumId,
          filePath: track.filePath,
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('un album est unique par couple (titre, artiste)', () async {
      final artistId = await insertArtist('Zaz', 'zaz');
      await insertAlbum('Recto Verso', artistId);

      await expectLater(
        insertAlbum('Recto Verso', artistId),
        throwsA(isA<SqliteException>()),
      );
    });

    test('une durée négative est refusée', () async {
      final artistId = await insertArtist('Zaz', 'zaz');
      final albumId = await insertAlbum('Recto Verso', artistId);

      await expectLater(
        insertTrack(
          title: 'X',
          titleNormalized: 'x',
          artistId: artistId,
          albumId: albumId,
          filePath: 'music/x.mp3',
          durationMs: -1,
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('un nom de playlist blanc est refusé', () async {
      await expectLater(
        db
            .into(db.playlists)
            .insert(
              PlaylistsCompanion.insert(
                name: '   ',
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('un morceau doit référencer un artiste existant', () async {
      await expectLater(
        insertTrack(
          title: 'Orphelin',
          titleNormalized: 'orphelin',
          artistId: 42,
          albumId: 42,
          filePath: 'music/orphelin.mp3',
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('supprimer un artiste encore référencé est refusé', () async {
      await insertSampleTrack();

      await expectLater(
        db.delete(db.artists).go(),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('supprimer un morceau supprime ses dépendances en cascade', () async {
    final trackId = await insertSampleTrack();
    final playlistId = await db
        .into(db.playlists)
        .insert(
          PlaylistsCompanion.insert(
            name: 'Soirée',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.playlistTracks)
        .insert(
          PlaylistTracksCompanion.insert(
            playlistId: playlistId,
            trackId: trackId,
            position: 0,
            addedAt: now,
          ),
        );
    await db
        .into(db.favorites)
        .insert(
          FavoritesCompanion.insert(trackId: Value(trackId), addedAt: now),
        );
    await db
        .into(db.playHistory)
        .insert(
          PlayHistoryCompanion.insert(
            trackId: trackId,
            playedAt: now,
            listenedMs: 60000,
            completed: true,
          ),
        );
    await db
        .into(db.queueItems)
        .insert(
          QueueItemsCompanion.insert(
            position: const Value(0),
            trackId: trackId,
            originalPosition: 0,
          ),
        );

    await (db.delete(db.tracks)..where((t) => t.id.equals(trackId))).go();

    expect(await db.select(db.playlistTracks).get(), isEmpty);
    expect(await db.select(db.favorites).get(), isEmpty);
    expect(await db.select(db.playHistory).get(), isEmpty);
    expect(await db.select(db.queueItems).get(), isEmpty);
    expect(await db.select(db.playlists).get(), hasLength(1));
  });

  group('index plein texte tracks_fts', () {
    test('« ete » retrouve « Été », sans tenir compte des accents', () async {
      final trackId = await insertSampleTrack();

      expect(await searchFts('ete'), [trackId]);
      expect(await searchFts('Été'), [trackId]);
      expect(await searchFts('zaz'), [trackId]);
      expect(await searchFts('verso'), [trackId]);
    });

    test(
      'suit la mise à jour d’un morceau, d’un artiste et d’un album',
      () async {
        final trackId = await insertSampleTrack();
        final track = await (db.select(
          db.tracks,
        )..where((t) => t.id.equals(trackId))).getSingle();

        await (db.update(db.tracks)..where((t) => t.id.equals(trackId))).write(
          const TracksCompanion(titleNormalized: Value('hiver')),
        );
        await (db.update(db.artists)..where((a) => a.id.equals(track.artistId)))
            .write(const ArtistsCompanion(nameNormalized: Value('isabelle')));
        await (db.update(db.albums)..where((a) => a.id.equals(track.albumId)))
            .write(const AlbumsCompanion(title: Value('Paris')));

        expect(await searchFts('ete'), isEmpty);
        expect(await searchFts('hiver'), [trackId]);
        expect(await searchFts('isabelle'), [trackId]);
        expect(await searchFts('paris'), [trackId]);
      },
    );

    test('retire un morceau supprimé', () async {
      final trackId = await insertSampleTrack();

      await (db.delete(db.tracks)..where((t) => t.id.equals(trackId))).go();

      expect(await searchFts('ete'), isEmpty);
    });
  });
}
