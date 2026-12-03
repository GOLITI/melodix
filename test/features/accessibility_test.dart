import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_router.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/domain/entities/play_history.dart';

import '../helpers/app_harness.dart';
import '../helpers/favorites_fakes.dart';
import '../helpers/history_fakes.dart';
import '../helpers/library_fakes.dart';
import '../helpers/playlist_fakes.dart';
import '../helpers/stats_fakes.dart';

/// Accessibilité des écrans principaux (TalkBack, cibles tactiles,
/// contrastes, texte agrandi), en thème clair et sombre.
void main() {
  final tracks = [
    for (var id = 1; id <= 12; id++)
      buildTrack(
        id: id,
        title: 'Morceau $id',
        trackNumber: id,
        path: '/m/$id.mp3',
      ),
  ];

  AppFakes fakes() => AppFakes(
    library: FakeLibraryRepository(
      tracks: tracks,
      albums: [buildAlbum(trackCount: 12)],
      artists: [buildArtist(trackCount: 12)],
    ),
    favorites: FakeFavoritesRepository(tracks: tracks.take(3).toList()),
    playlists: FakePlaylistRepository(
      playlists: [FakePlaylist(1, 'Route', tracks)],
      recent: tracks,
    ),
    stats: FakeStatsRepository(
      summary: (window) => ListeningSummary.fromBuckets(
        window,
        listened: const Duration(hours: 2),
        plays: 12,
        listenedByBucket: {
          for (final start in window.bucketStarts)
            start: const Duration(minutes: 10),
        },
      ),
      top: (category, metric) => [
        for (final track in tracks.take(5))
          TopItem(
            id: track.id,
            title: track.title,
            subtitle: track.artistName,
            plays: 3,
            listened: const Duration(minutes: 9),
            track: track,
          ),
      ],
    ),
    history: FakeHistoryRepository(
      entries: [
        for (final track in tracks)
          PlayHistoryEntry(
            id: track.id,
            track: track,
            playedAt: DateTime(2026, 12, 3, 8).add(Duration(hours: track.id)),
            listened: const Duration(seconds: 45),
            completed: true,
          ),
      ],
    ),
  );

  final routes = [
    AppRoutes.library,
    AppRoutes.album(1),
    AppRoutes.artist(1),
    AppRoutes.favorites,
    AppRoutes.search,
    AppRoutes.playlists,
    AppRoutes.playlist(1),
    AppRoutes.recentlyAdded,
    AppRoutes.recentlyPlayed,
    AppRoutes.mostPlayed,
    AppRoutes.history,
    AppRoutes.stats,
    AppRoutes.settings,
    AppRoutes.hiddenTracks,
    AppRoutes.excludedFolders,
    AppRoutes.equalizer,
    AppRoutes.nowPlaying,
    AppRoutes.queue,
  ];

  /// Lance l'application, mini lecteur affiché (morceau en cours).
  Future<void> pumpWithPlayer(WidgetTester tester) async {
    await pumpMelodixApp(tester, fakes());
    await tester.tap(find.text('Morceau 1'));
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String location) async {
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(appRouterProvider)
        .go(location);
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'libellés, cibles tactiles et contrastes (${brightness.name})',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final semantics = tester.ensureSemantics();
        await pumpWithPlayer(tester);

        final failures = <String>[];
        Future<void> check(String screen) async {
          for (final guideline in [
            labeledTapTargetGuideline,
            androidTapTargetGuideline,
            textContrastGuideline,
          ]) {
            final result = await guideline.evaluate(tester);
            if (!result.passed) {
              failures.add(
                '$screen — ${guideline.description}\n${result.reason}',
              );
            }
          }
        }

        for (final route in routes) {
          await go(tester, route);
          await check(route);
        }
        await go(tester, AppRoutes.library);
        await tester.tap(find.byTooltip('Ouvrir le menu'));
        await tester.pumpAndSettle();
        await check('menu latéral');

        expect(failures, isEmpty, reason: failures.join('\n\n'));
        semantics.dispose();
      },
    );
  }

  testWidgets('texte agrandi à 200 % : aucun débordement', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWithPlayer(tester);

    final failures = <String>[];
    void check(String screen) {
      final error = tester.takeException();
      if (error != null) {
        failures.add('$screen : $error');
      }
    }

    check('démarrage');
    for (final route in routes) {
      await go(tester, route);
      check(route);
    }
    await go(tester, AppRoutes.library);
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    check('menu latéral');

    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
