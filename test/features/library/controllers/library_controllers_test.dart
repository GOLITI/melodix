import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/features/library/controllers/audio_permission_controller.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/controllers/library_sort_controllers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  group('AudioPermissionController', () {
    late FakePermissionService service;
    late ProviderContainer container;

    setUp(() {
      service = FakePermissionService(
        status: AudioPermissionStatus.denied,
        requestResult: AudioPermissionStatus.permanentlyDenied,
      );
      container = ProviderContainer.test(
        retry: noAutomaticRetry,
        overrides: AppFakes(permission: service).overrides,
      );
    });

    Future<AudioPermissionStatus> status() =>
        container.read(audioPermissionControllerProvider.future);

    AudioPermissionController notifier() =>
        container.read(audioPermissionControllerProvider.notifier);

    test('demande puis conserve le refus définitif au retour', () async {
      expect(await status(), AudioPermissionStatus.denied);

      await notifier().request();
      expect(await status(), AudioPermissionStatus.permanentlyDenied);

      // Android renvoie « refusé » à une simple vérification.
      service.status = AudioPermissionStatus.denied;
      await notifier().refresh();
      expect(await status(), AudioPermissionStatus.permanentlyDenied);

      service.status = AudioPermissionStatus.granted;
      await notifier().refresh();
      expect(await status(), AudioPermissionStatus.granted);
    });

    test('ouvre les réglages ; une erreur est exposée', () async {
      await status();
      await notifier().openSettings();
      expect(service.settingsCalls, 1);

      service.settingsError = const PermissionFailure('réglages');
      await notifier().openSettings();
      expect(
        container.read(audioPermissionControllerProvider).error,
        isA<PermissionFailure>(),
      );
    });

    test('notifications : une seule demande, échec sans effet', () async {
      service.notificationError = const PermissionFailure('notifications');
      await notifier().requestNotificationsOnce();
      await notifier().requestNotificationsOnce();

      expect(service.notificationRequests, 1);
      expect(await status(), AudioPermissionStatus.denied);
    });
  });

  group('LibraryScanController', () {
    late AppDatabase db;
    late FakeSettingsRepository settings;
    late AppFakes fakes;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      settings = FakeSettingsRepository();
      fakes = AppFakes(
        settings: settings,
        library: LibraryRepositoryImpl(db.libraryDao),
        scanner: FakeAudioScanner([stamp('/m/a.mp3'), stamp('/m/b.mp3')]),
      );
      container = ProviderContainer.test(overrides: fakes.overrides);
    });

    tearDown(() async {
      await db.close();
      await settings.dispose();
    });

    LibraryScanController notifier() =>
        container.read(libraryScanControllerProvider.notifier);

    test('expose la progression puis le bilan', () async {
      final states = <LibraryScanState>[];
      container.listen(
        libraryScanControllerProvider,
        (_, next) => states.add(next),
      );

      await notifier().scan(ScanMode.incremental);

      expect(states.first.isRunning, isTrue);
      expect(
        states.map((state) => state.progress?.phase),
        containsAllInOrder([ScanPhase.listing, ScanPhase.reading]),
      );
      final last = container.read(libraryScanControllerProvider);
      expect(last.isRunning, isFalse);
      expect(last.lastReport!.added, 2);
      expect(last.failure, isNull);
    });

    test('un seul scan à la fois ; scan de démarrage unique', () async {
      fakes.scanner.pending = Completer();

      final first = notifier().scan(ScanMode.incremental);
      final second = notifier().scan(ScanMode.full);
      fakes.scanner.pending!.complete();
      await Future.wait([first, second]);
      expect(fakes.scanner.calls, 1);

      fakes.scanner.pending = null;
      await notifier().scanOnStartup();
      await notifier().scanOnStartup();
      expect(fakes.scanner.calls, 2);
    });

    test('un échec est exposé sans perdre le bilan précédent', () async {
      await notifier().scan(ScanMode.incremental);
      fakes.scanner.error = const StorageFailure('stockage');

      await notifier().scan(ScanMode.incremental);

      final state = container.read(libraryScanControllerProvider);
      expect(state.failure, isA<StorageFailure>());
      expect(state.lastReport, isNotNull);
      expect(state.isRunning, isFalse);
    });

    test('une erreur imprévue termine le scan au lieu de le bloquer', () async {
      fakes.artworkCache.unexpectedError = ArgumentError('non transférable');

      await notifier().scan(ScanMode.incremental);

      final state = container.read(libraryScanControllerProvider);
      expect(state.isRunning, isFalse);
      expect(state.failure, isA<UnexpectedFailure>());
    });

    test('les listes suivent le tri persisté', () async {
      await notifier().scan(ScanMode.incremental);
      container.listen(libraryTracksProvider, (_, _) {});

      expect(
        (await container.read(libraryTracksProvider.future))
            .map((t) => t.title),
        ['a.mp3', 'b.mp3'],
      );

      await container
          .read(trackSortControllerProvider.notifier)
          .select(const LibrarySort(TrackSortField.title, ascending: false));
      await pumpEventQueue();

      expect(
        (await container.read(libraryTracksProvider.future))
            .map((t) => t.title),
        ['b.mp3', 'a.mp3'],
      );
      expect(await settings.read(SettingKeys.trackSort), 'title:desc');
    });
  });

  group('contrôleurs de tri', () {
    test('valeurs par défaut et erreur d’écriture exposée', () async {
      final settings = _MockSettingsRepository();
      when(() => settings.watch(any())).thenAnswer((_) => Stream.value(null));
      when(() => settings.write(any(), any()))
          .thenThrow(const DatabaseFailure('écriture'));
      final container = ProviderContainer.test(
        retry: noAutomaticRetry,
        overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
      );
      container
        ..listen(trackSortControllerProvider, (_, _) {})
        ..listen(albumSortControllerProvider, (_, _) {})
        ..listen(artistSortControllerProvider, (_, _) {});

      expect(
        await container.read(albumSortControllerProvider.future),
        DefaultSorts.albums,
      );
      expect(
        await container.read(artistSortControllerProvider.future),
        DefaultSorts.artists,
      );

      await container
          .read(albumSortControllerProvider.notifier)
          .select(const LibrarySort(AlbumSortField.year));
      await container
          .read(artistSortControllerProvider.notifier)
          .select(const LibrarySort(ArtistSortField.trackCount));
      await container
          .read(trackSortControllerProvider.notifier)
          .select(const LibrarySort(TrackSortField.duration));

      expect(container.read(albumSortControllerProvider).error, isA<Failure>());
      expect(
        container.read(artistSortControllerProvider).error,
        isA<Failure>(),
      );
      expect(container.read(trackSortControllerProvider).error, isA<Failure>());
    });
  });
}

class _MockSettingsRepository extends Mock implements SettingsRepository {}
