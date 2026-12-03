import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_router.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/features/library/ui/widgets/selection_bar.dart';

import '../helpers/app_harness.dart';
import '../helpers/favorites_fakes.dart';
import '../helpers/history_fakes.dart';
import '../helpers/library_fakes.dart';
import '../helpers/playlist_fakes.dart';
import '../helpers/stats_fakes.dart';

/// Aucun écran ne déborde en paysage (téléphone tourné : 873 × 360, barres système déduites), même
/// avec le mini lecteur affiché.
void main() {
  final tracks = [
    for (var id = 1; id <= 30; id++)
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
      albums: [buildAlbum(trackCount: 30)],
      artists: [buildArtist(trackCount: 30)],
    ),
    favorites: FakeFavoritesRepository(tracks: tracks.take(5).toList()),
    playlists: FakePlaylistRepository(
      playlists: [FakePlaylist(1, 'Route', tracks)],
      recent: tracks,
    ),
    stats: FakeStatsRepository(
      summary: (window) => ListeningSummary.fromBuckets(
        window,
        listened: const Duration(hours: 2),
        plays: 30,
        listenedByBucket: {
          for (final start in window.bucketStarts)
            start: const Duration(minutes: 10),
        },
      ),
      top: (category, metric) => [
        for (final track in tracks.take(10))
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

  Future<void> pumpLandscape(WidgetTester tester, AppFakes fakes) async {
    await pumpMelodixApp(tester, fakes, logicalWidth: 873, logicalHeight: 412);
    // Mini lecteur visible : le cas le plus contraint.
    await tester.tap(find.text('Morceau 1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> go(WidgetTester tester, String location) async {
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(appRouterProvider)
        .go(location);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: location);
  }

  testWidgets('bibliothèque et ses trois onglets', (tester) async {
    await pumpLandscape(tester, fakes());

    for (final tab in ['Albums', 'Artistes', 'Morceaux']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('détails, favoris, paramètres et Now Playing', (tester) async {
    await pumpLandscape(tester, fakes());

    await go(tester, AppRoutes.album(1));
    await go(tester, AppRoutes.artist(1));
    await go(tester, AppRoutes.favorites);
    await go(tester, AppRoutes.playlists);
    await go(tester, AppRoutes.playlist(1));
    await go(tester, AppRoutes.recentlyAdded);
    await go(tester, AppRoutes.recentlyPlayed);
    await go(tester, AppRoutes.mostPlayed);
    await go(tester, AppRoutes.history);
    await go(tester, AppRoutes.stats);
    await go(tester, AppRoutes.hiddenTracks);
    await go(tester, AppRoutes.settings);
    await go(tester, AppRoutes.nowPlaying);
    await go(tester, AppRoutes.queue);
    await go(tester, AppRoutes.search);
  });

  testWidgets('barre de sélection', (tester) async {
    await pumpLandscape(tester, fakes());

    await tester.longPress(find.widgetWithText(ListTile, 'Morceau 2'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(SelectionBar), matching: find.text('1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('feuille de filtres', (tester) async {
    await pumpLandscape(tester, fakes());

    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();

    expect(find.text('Appliquer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiroir de navigation', (tester) async {
    await pumpLandscape(tester, fakes());

    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('écran d’autorisation', (tester) async {
    await pumpMelodixApp(
      tester,
      AppFakes(
        permission: FakePermissionService(status: AudioPermissionStatus.denied),
      ),
      logicalWidth: 873,
      logicalHeight: 360,
    );

    expect(find.text('Accédez à votre musique'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
