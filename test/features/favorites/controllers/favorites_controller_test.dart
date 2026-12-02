import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/features/favorites/controllers/favorites_controller.dart';

import '../../../helpers/favorites_fakes.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  final tracks = [buildTrack(title: 'A'), buildTrack(id: 2, title: 'B')];
  late FakeFavoritesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeFavoritesRepository(tracks: [tracks.first])
      ..lookup = (id) => tracks.firstWhere((track) => track.id == id);
    container = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [favoritesRepositoryProvider.overrideWithValue(repository)],
    );
  });
  tearDown(() => container.dispose());

  test('chaque cœur suit le flux des favoris', () async {
    final first = container.listen(isFavoriteProvider(1), (_, _) {});
    final second = container.listen(isFavoriteProvider(2), (_, _) {});
    await container.read(favoriteIdsProvider.future);
    expect(first.read(), isTrue);
    expect(second.read(), isFalse);

    final controller = container.read(favoritesControllerProvider.notifier);
    expect(await controller.toggle(2), isTrue);
    await pumpEventQueue();
    expect(second.read(), isTrue);

    expect(await controller.toggle(1), isFalse);
    await pumpEventQueue();
    expect(first.read(), isFalse);
  });

  test('la liste des favoris est réémise à chaque changement', () async {
    final list = container.listen(favoriteTracksProvider, (_, _) {});
    await container.read(favoriteTracksProvider.future);
    expect(list.read().value!.map((track) => track.id), [1]);

    await container.read(favoritesControllerProvider.notifier).toggle(2);
    await pumpEventQueue();

    expect(list.read().value!.map((track) => track.id), [2, 1]);
  });

  test('un échec d’écriture remonte à l’appelant', () async {
    repository.writeError = const DatabaseFailure('écriture');

    await expectLater(
      container.read(favoritesControllerProvider.notifier).toggle(2),
      throwsA(isA<DatabaseFailure>()),
    );
  });

  test('une erreur de lecture est exposée par le flux', () async {
    repository.readError = const DatabaseFailure('lecture');
    final ids = container.listen(favoriteIdsProvider, (_, _) {});
    await pumpEventQueue();

    expect(ids.read().error, isA<DatabaseFailure>());
    expect(container.read(isFavoriteProvider(1)), isFalse);
  });
}
