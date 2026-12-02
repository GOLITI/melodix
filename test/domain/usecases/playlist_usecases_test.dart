import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/usecases/playlist_usecases.dart';

import '../../helpers/library_fakes.dart';
import '../../helpers/playlist_fakes.dart';

void main() {
  final tracks = [
    for (var id = 1; id <= 4; id++) buildTrack(id: id, title: 'T$id'),
  ];
  late FakePlaylistRepository repository;

  setUp(() {
    repository = FakePlaylistRepository(
      playlists: [FakePlaylist(1, 'Route', tracks.take(2).toList())],
    )..lookup = (id) => tracks.firstWhere((track) => track.id == id);
  });

  group('nom', () {
    test('nettoyé : espaces de bord retirés, internes réduits', () {
      expect(normalizePlaylistName('  Ma   route  '), 'Ma route');
    });

    test('vide ou blanc : refusé', () {
      expect(
        () => normalizePlaylistName('   '),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('création et renommage appliquent la règle', () async {
      final id = await CreatePlaylist(repository)('  Été  ');
      expect(repository.byName('Été').id, id);

      await RenamePlaylist(repository)(id, 'Route');
      expect(
        repository.playlists.where((p) => p.name == 'Route'),
        hasLength(2),
      );

      await expectLater(
        CreatePlaylist(repository)(''),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        RenamePlaylist(repository)(id, ' '),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('ajout', () {
    late AddTracksToPlaylist add;
    setUp(() => add = AddTracksToPlaylist(repository));

    test('sans doublon : ajout à la fin', () async {
      final result = await add(1, [3, 4]);

      expect((result as TracksAdded).count, 2);
      expect(repository.titlesOf('Route'), ['T1', 'T2', 'T3', 'T4']);
    });

    test('doublon : rien n’est ajouté, l’utilisateur décide', () async {
      final result = await add(1, [2, 3]);

      expect(result, isA<DuplicatesFound>());
      expect((result as DuplicatesFound).duplicateIds, {2});
      expect(result.total, 2);
      expect(repository.titlesOf('Route'), ['T1', 'T2']);
    });

    test('ignorer les doublons ou ajouter quand même', () async {
      final skipped = await add(1, [2, 3], policy: DuplicatePolicy.skip);
      expect((skipped as TracksAdded).count, 1);
      expect(repository.titlesOf('Route'), ['T1', 'T2', 'T3']);

      final forced = await add(1, [1], policy: DuplicatePolicy.add);
      expect((forced as TracksAdded).count, 1);
      expect(repository.titlesOf('Route'), ['T1', 'T2', 'T3', 'T1']);
    });

    test('liste vide : rien à faire', () async {
      expect(((await add(1, [])) as TracksAdded).count, 0);
    });
  });

  group('réorganisation', () {
    test('déplacement vers le bas et vers le haut', () {
      expect(ReorderPlaylist.moved([1, 2, 3, 4], 0, 2), [2, 3, 1, 4]);
      expect(ReorderPlaylist.moved([1, 2, 3, 4], 3, 1), [1, 4, 2, 3]);
      expect(() => ReorderPlaylist.moved([1, 2], 0, 2), throwsRangeError);
    });

    test('enregistre le nouvel ordre ; sans déplacement, rien', () async {
      final reorder = ReorderPlaylist(repository);
      final entries = repository.byName('Route').entries;

      await reorder(1, entries, 0, 0);
      expect(repository.titlesOf('Route'), ['T1', 'T2']);

      await reorder(1, entries, 0, 1);
      expect(repository.titlesOf('Route'), ['T2', 'T1']);
    });
  });
}
