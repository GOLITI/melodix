import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/domain/entities/playlist.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';
import 'package:melodix/features/playlists/controllers/playlist_controllers.dart';

import '../../../helpers/library_fakes.dart';
import '../../../helpers/playlist_fakes.dart';

void main() {
  final tracks = [
    for (var id = 1; id <= 3; id++) buildTrack(id: id, title: 'T$id'),
  ];
  late FakePlaylistRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakePlaylistRepository(
      playlists: [
        FakePlaylist(1, 'Route', [tracks.first]),
      ],
      recent: tracks.reversed.toList(),
    )..lookup = (id) => tracks.firstWhere((track) => track.id == id);
    container = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [playlistRepositoryProvider.overrideWithValue(repository)],
    );
  });
  tearDown(() => container.dispose());

  PlaylistsController controller() =>
      container.read(playlistsControllerProvider.notifier);

  test('les flux suivent création, renommage, ajout et suppression', () async {
    final list = container.listen(playlistsProvider, (_, _) {});
    final entries = container.listen(playlistEntriesProvider(1), (_, _) {});
    final detail = container.listen(playlistDetailProvider(1), (_, _) {});
    await container.read(playlistsProvider.future);
    await container.read(playlistEntriesProvider(1).future);
    await container.read(playlistDetailProvider(1).future);

    final id = await controller().create(' Été ');
    await controller().rename(1, 'Aube');
    await pumpEventQueue();
    expect(list.read().value!.map((p) => p.name), ['Aube', 'Été']);

    final result = await controller().addTracks(1, [1, 2]);
    expect(result, isA<DuplicatesFound>());
    await controller().addTracks(1, [1, 2], policy: DuplicatePolicy.skip);
    await pumpEventQueue();
    expect(entries.read().value!.map((e) => e.track.id), [1, 2]);
    expect(detail.read().value!.trackCount, 2);

    await controller().reorder(1, entries.read().value!, 1, 0);
    await pumpEventQueue();
    expect(entries.read().value!.map((e) => e.track.id), [2, 1]);

    await controller().removeEntry(1, 0);
    await controller().delete(id);
    await pumpEventQueue();
    expect(list.read().value!.map((p) => p.name), ['Aube']);
  });

  test('« Récemment ajoutés » et erreurs de lecture', () async {
    final recent = container.listen(recentlyAddedProvider, (_, _) {});
    await container.read(recentlyAddedProvider.future);
    expect(recent.read().value!.map((track) => track.id), [3, 2, 1]);

    repository.readError = const DatabaseFailure('lecture');
    container.invalidate(playlistsProvider);
    final list = container.listen(playlistsProvider, (_, _) {});
    await pumpEventQueue();
    expect(list.read().error, isA<DatabaseFailure>());
  });

  test('nom vide refusé, écriture en échec remontée', () async {
    await expectLater(
      controller().create('  '),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      controller().rename(1, ''),
      throwsA(isA<ValidationFailure>()),
    );
    repository.writeError = const DatabaseFailure('écriture');
    await expectLater(
      controller().create('Nouveau'),
      throwsA(isA<DatabaseFailure>()),
    );
  });

  test('sélection multiple : ordre de sélection, bascule, vidage', () {
    final selection = container.read(trackSelectionProvider.notifier);
    final selecting = container.listen(isSelectingProvider, (_, _) {});
    final second = container.listen(isTrackSelectedProvider(2), (_, _) {});

    selection
      ..toggle(tracks[1])
      ..toggle(tracks[0]);
    expect(container.read(trackSelectionProvider), <Track>[
      tracks[1],
      tracks[0],
    ]);
    expect(selecting.read(), isTrue);
    expect(second.read(), isTrue);

    selection.toggle(tracks[1]);
    expect(second.read(), isFalse);

    selection.clear();
    expect(selecting.read(), isFalse);
  });
}
