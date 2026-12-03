import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/audio/audio_handler_provider.dart';
import 'package:melodix/data/audio/equalizer_port_impl.dart';
import 'package:melodix/data/audio/melodix_audio_handler.dart';
import 'package:melodix/data/datasources/system/app_info.dart';
import 'package:melodix/data/datasources/system/artwork_cache_impl.dart';
import 'package:melodix/data/datasources/system/audio_metadata_extractor_impl.dart';
import 'package:melodix/data/datasources/system/file_deletion_impl.dart';
import 'package:melodix/data/datasources/system/file_share_impl.dart';
import 'package:melodix/data/datasources/system/file_system_audio_scanner.dart';
import 'package:melodix/data/datasources/system/permission_service_impl.dart';
import 'package:melodix/data/repositories/favorites_repository_impl.dart';
import 'package:melodix/data/repositories/history_repository_impl.dart';
import 'package:melodix/data/repositories/library_repository_impl.dart';
import 'package:melodix/data/repositories/playlist_repository_impl.dart';
import 'package:melodix/data/repositories/search_repository_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/data/repositories/stats_repository_impl.dart';
import 'package:melodix/domain/repositories/library_repository.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/domain/services/queue_manager.dart';
import 'package:melodix/features/stats/controllers/stats_controllers.dart';

import 'equalizer_fakes.dart';
import 'fake_settings_repository.dart';
import 'favorites_fakes.dart';
import 'history_fakes.dart';
import 'library_fakes.dart';
import 'playback_fakes.dart';
import 'playlist_fakes.dart';
import 'search_fakes.dart';
import 'share_fakes.dart';
import 'stats_fakes.dart';

/// Dépendances simulées de l'application pour les tests de widgets.
final class AppFakes {
  AppFakes({
    SettingsRepository? settings,
    LibraryRepository? library,
    FakePermissionService? permission,
    FakeAudioScanner? scanner,
    FakeFavoritesRepository? favorites,
    FakePlaylistRepository? playlists,
    FakeSearchRepository? search,
    FakeHistoryRepository? history,
    FakeStatsRepository? stats,
    FakeEqualizerPort? equalizer,
  }) : equalizer =
           equalizer ?? FakeEqualizerPort(spec: FakeEqualizerPort.fiveBands),
       stats = stats ?? FakeStatsRepository(),
       history = history ?? FakeHistoryRepository(),
       search = search ?? FakeSearchRepository(),
       favorites = favorites ?? FakeFavoritesRepository(),
       playlists = playlists ?? FakePlaylistRepository(),
       settings = settings ?? FakeSettingsRepository(),
       library = library ?? FakeLibraryRepository(),
       permission = permission ?? FakePermissionService(),
       scanner = scanner ?? FakeAudioScanner() {
    if (this.library case final FakeLibraryRepository library) {
      this.favorites.lookup = (id) =>
          library.tracks.where((track) => track.id == id).firstOrNull;
      this.playlists.lookup = this.favorites.lookup;
      this.history.lookup = this.favorites.lookup;
    }
    audioHandler = MelodixAudioHandler(
      player: player,
      queue: QueueManager(),
      session: session,
      library: this.library,
      history: this.history,
      clock: () => now,
    );
  }

  final SettingsRepository settings;
  final LibraryRepository library;
  final FakePermissionService permission;
  final FakeAudioScanner scanner;
  final FakeFavoritesRepository favorites;
  final FakePlaylistRepository playlists;
  final FakeSearchRepository search;
  final FakeHistoryRepository history;
  final FakeStatsRepository stats;

  /// Égaliseur simulé (5 bandes connues par défaut).
  final FakeEqualizerPort equalizer;

  /// Horloge du lecteur (comptage des écoutes) et des statistiques.
  DateTime now = DateTime(2026, 12, 3, 10);
  final FakeMetadataExtractor extractor = FakeMetadataExtractor();
  final FakeArtworkCache artworkCache = FakeArtworkCache();
  final FakeFileShare share = FakeFileShare();
  final FakeFileDeletion deletion = FakeFileDeletion();

  /// Lecteur réel branché sur un moteur audio simulé.
  final FakeAudioPlayer player = FakeAudioPlayer();
  final FakePlaybackSessionRepository session = FakePlaybackSessionRepository();
  late final MelodixAudioHandler audioHandler;

  List<Override> get overrides => [
    settingsRepositoryProvider.overrideWithValue(settings),
    libraryRepositoryProvider.overrideWithValue(library),
    favoritesRepositoryProvider.overrideWithValue(favorites),
    playlistRepositoryProvider.overrideWithValue(playlists),
    searchRepositoryProvider.overrideWithValue(search),
    historyRepositoryProvider.overrideWithValue(history),
    statsRepositoryProvider.overrideWithValue(stats),
    statsClockProvider.overrideWithValue(() => now),
    permissionServiceProvider.overrideWithValue(permission),
    audioScannerServiceProvider.overrideWithValue(scanner),
    metadataExtractorProvider.overrideWithValue(extractor),
    artworkCacheProvider.overrideWithValue(artworkCache),
    fileShareProvider.overrideWithValue(share),
    fileDeletionProvider.overrideWithValue(deletion),
    equalizerPortProvider.overrideWithValue(equalizer),
    appVersionProvider.overrideWith((ref) async => '1.0.0'),
    audioHandlerProvider.overrideWith((ref) async => audioHandler),
  ];
}

/// Lance l'application complète en français, sur un écran de téléphone,
/// avec [fakes].
Future<void> pumpMelodixApp(
  WidgetTester tester,
  AppFakes fakes, {
  bool settle = true,
  double logicalWidth = 412,
  double logicalHeight = 915,
}) async {
  tester.platformDispatcher
    ..localesTestValue = const [Locale('fr', 'FR')]
    // Animations en boucle (indicateur de lecture) figées : sinon
    // pumpAndSettle ne se termine jamais.
    ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  // Écran de téléphone (412 × 915 points logiques par défaut).
  tester.view
    ..physicalSize = Size(logicalWidth * 3, logicalHeight * 3)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: fakes.overrides,
      child: const MelodixApp(),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}
