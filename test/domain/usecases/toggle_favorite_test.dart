import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/usecases/toggle_favorite.dart';

import '../../helpers/favorites_fakes.dart';
import '../../helpers/library_fakes.dart';

void main() {
  late FakeFavoritesRepository repository;
  late ToggleFavorite toggle;

  setUp(() {
    final track = buildTrack(id: 7);
    repository = FakeFavoritesRepository()
      ..lookup = (id) => id == track.id ? track : null;
    toggle = ToggleFavorite(repository);
  });

  test('ajoute un morceau absent des favoris', () async {
    expect(await toggle(7, isFavorite: false), isTrue);
    expect(repository.ids, [7]);
  });

  test('retire un morceau déjà favori', () async {
    await toggle(7, isFavorite: false);

    expect(await toggle(7, isFavorite: true), isFalse);
    expect(repository.ids, isEmpty);
  });

  test('propage l’échec d’écriture', () async {
    repository.writeError = const DatabaseFailure('écriture');

    await expectLater(
      toggle(7, isFavorite: false),
      throwsA(isA<DatabaseFailure>()),
    );
  });
}
