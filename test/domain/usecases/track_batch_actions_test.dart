import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/usecases/track_batch_actions.dart';

import '../../helpers/favorites_fakes.dart';
import '../../helpers/library_fakes.dart';
import '../../helpers/share_fakes.dart';

void main() {
  final hundred = [
    for (var id = 1; id <= 100; id++) buildTrack(id: id, path: '/m/$id.mp3'),
  ];
  final ids = [for (final track in hundred) track.id];

  group('favoris d’une sélection', () {
    late FakeFavoritesRepository favorites;
    late ToggleFavorites toggle;

    setUp(() {
      favorites = FakeFavoritesRepository()..lookup = (id) => hundred[id - 1];
      toggle = ToggleFavorites(favorites);
    });

    test('100 morceaux ajoutés, puis tous retirés', () async {
      expect(await toggle(ids, favoriteIds: const {}), isTrue);
      expect(favorites.ids.toSet(), ids.toSet());

      expect(await toggle(ids, favoriteIds: favorites.ids.toSet()), isFalse);
      expect(favorites.ids, isEmpty);
    });

    test('sélection mixte : tous ajoutés, sans doublon', () async {
      await favorites.setFavorite(3, isFavorite: true);

      expect(await toggle([1, 2, 3], favoriteIds: {3}), isTrue);
      expect(favorites.ids.toSet(), {1, 2, 3});
      expect(favorites.ids, hasLength(3));
    });
  });

  group('suppression définitive', () {
    late FakeFileDeletion files;
    late FakeLibraryRepository library;
    late DeleteTracks delete;
    final paths = [for (final track in hundred) track.filePath];

    setUp(() {
      files = FakeFileDeletion();
      library = FakeLibraryRepository(tracks: hundred);
      delete = DeleteTracks(files, library);
    });

    test('100 fichiers supprimés, puis retirés de la base', () async {
      expect(await delete(paths), isTrue);
      expect(files.deleted, paths);
      expect(library.deletedPaths, paths);
    });

    test('refus du système : rien n’est retiré de la base', () async {
      files.accept = false;
      expect(await delete(paths), isFalse);
      expect(library.deletedPaths, isEmpty);
    });

    test('sélection vide : rien n’est demandé', () async {
      expect(await delete(const []), isFalse);
      expect(files.deleted, isEmpty);
    });
  });

  test('masquer 100 morceaux puis annuler', () async {
    final library = FakeLibraryRepository(tracks: hundred);
    final hide = HideTracks(library);

    await hide(ids);
    expect(library.hiddenIds, ids.toSet());

    await hide.undo(ids);
    expect(library.hiddenIds, isEmpty);
  });
}
