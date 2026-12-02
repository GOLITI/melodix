import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_router.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/features/playback/ui/mini_player.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';
import '../../../helpers/playlist_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Un', path: '/m/1.mp3', trackNumber: 1),
    buildTrack(id: 2, title: 'Deux', path: '/m/2.mp3', trackNumber: 2),
    buildTrack(id: 3, title: 'Trois', path: '/m/3.mp3', trackNumber: 3),
    buildTrack(id: 4, title: 'Quatre', path: '/m/4.mp3', trackNumber: 4),
  ];

  AppFakes fakesWith({List<FakePlaylist> playlists = const []}) => AppFakes(
    library: FakeLibraryRepository(
      tracks: tracks,
      albums: [buildAlbum(trackCount: 4)],
      artists: [buildArtist(trackCount: 4)],
    ),
    playlists: FakePlaylistRepository(playlists: playlists),
  );

  List<String> queueTitles(AppFakes fakes) => [
    for (final track in fakes.audioHandler.info.queue) track.title,
  ];

  /// Lance « Un » puis ouvre la file depuis Now Playing.
  Future<void> openQueue(WidgetTester tester, AppFakes fakes) async {
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.widgetWithText(ListTile, 'Un'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MiniPlayer));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("File d'attente"));
    await tester.pumpAndSettle();
  }

  Finder upNextRow(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(InkWell));

  testWidgets('en cours, à suivre et durée restante', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    expect(find.text('EN COURS'), findsOneWidget);
    expect(find.text('À SUIVRE'), findsOneWidget);
    expect(find.text('Lecture'), findsOneWidget);
    expect(find.text('3 titres restants • 12 min'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    // Un appui saute au morceau.
    await tester.tap(upNextRow('Trois').first);
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack!.title, 'Trois');
    expect(find.text('1 titre restant • 6 min'), findsOneWidget);
  });

  testWidgets('retrait par le bouton puis annulation', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    await tester.tap(find.byTooltip('Retirer de la file').at(1));
    await tester.pumpAndSettle();
    expect(queueTitles(fakes), ['Un', 'Deux', 'Quatre']);
    expect(find.text('Trois'), findsNothing);
    expect(find.text('« Trois » retiré de la file.'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(queueTitles(fakes), ['Un', 'Deux', 'Trois', 'Quatre']);
    expect(fakes.audioHandler.info.currentTrack!.title, 'Un');
  });

  testWidgets('retrait par glissement vers la gauche', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    await tester.drag(find.text('Deux'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(queueTitles(fakes), ['Un', 'Trois', 'Quatre']);
    expect(find.text('Deux'), findsNothing);
  });

  testWidgets('réorganisation par la poignée', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_indicator).first),
    );
    for (var step = 0; step < 40; step++) {
      await gesture.moveBy(const Offset(0, 4));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(queueTitles(fakes), ['Un', 'Trois', 'Quatre', 'Deux']);
    expect(fakes.audioHandler.info.currentTrack!.title, 'Un');
  });

  testWidgets('vider la suite avec confirmation', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    await tester.tap(find.byTooltip('Options de la file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vider la suite'));
    await tester.pumpAndSettle();
    expect(find.text('Vider la suite ?'), findsOneWidget);
    await tester.tap(find.text('Vider'));
    await tester.pumpAndSettle();

    expect(queueTitles(fakes), ['Un']);
    expect(find.text('Rien à suivre'), findsOneWidget);
    expect(find.text('Aucun titre restant • 3 min'), findsOneWidget);
  });

  testWidgets('enregistrer la file comme playlist', (tester) async {
    final fakes = fakesWith();
    await openQueue(tester, fakes);

    await tester.tap(find.byTooltip('Options de la file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer comme playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Soirée');
    await tester.pump();
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    expect(fakes.playlists.titlesOf('Soirée'), [
      'Un',
      'Deux',
      'Trois',
      'Quatre',
    ]);
    expect(find.text('File enregistrée dans « Soirée ».'), findsOneWidget);
  });

  testWidgets('file vide : explication, sans menu', (tester) async {
    await pumpMelodixApp(tester, fakesWith());
    unawaited(
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
          .read(appRouterProvider)
          .push(AppRoutes.queue),
    );
    await tester.pumpAndSettle();

    expect(find.text("File d'attente vide"), findsOneWidget);
    expect(find.byTooltip('Options de la file'), findsNothing);
  });

  testWidgets('album : lire ensuite et ajouter à la fin', (tester) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.widgetWithText(ListTile, 'Deux'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Album'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Options de file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire ensuite'));
    await tester.pumpAndSettle();

    expect(find.text('4 morceaux seront lus ensuite.'), findsOneWidget);
    expect(fakes.audioHandler.info.queue, hasLength(8));
    expect(fakes.audioHandler.info.upcoming.first.title, 'Un');
    expect(fakes.audioHandler.info.currentTrack!.title, 'Deux');
  });

  testWidgets('playlist : ajouter à la fin depuis la carte', (tester) async {
    final fakes = fakesWith(
      playlists: [FakePlaylist(1, 'Route', tracks.take(2).toList())],
    );
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.widgetWithText(ListTile, 'Quatre'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter à la fin'));
    await tester.pumpAndSettle();

    expect(find.text('2 morceaux ajoutés à la file.'), findsOneWidget);
    expect(queueTitles(fakes).skip(4), ['Un', 'Deux']);
  });
}
