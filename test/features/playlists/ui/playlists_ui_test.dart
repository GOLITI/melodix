import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/features/library/ui/widgets/selection_bar.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';
import '../../../helpers/playlist_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Get Lucky', path: '/m/1.mp3'),
    buildTrack(id: 2, title: 'Instant Crush', albumId: 2, path: '/m/2.mp3'),
    buildTrack(id: 3, title: 'One More Time', albumId: 3, path: '/m/3.mp3'),
  ];

  AppFakes fakesWith({List<FakePlaylist> playlists = const []}) => AppFakes(
    library: FakeLibraryRepository(tracks: tracks),
    playlists: FakePlaylistRepository(
      playlists: playlists,
      recent: tracks.reversed.toList(),
    ),
  );

  Future<void> openPlaylists(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
  }

  Future<void> openRowActions(WidgetTester tester, String title) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, title),
        matching: find.byTooltip("Plus d'actions"),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('création : nom vide refusé, playlist ajoutée', (tester) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);
    await openPlaylists(tester);

    expect(find.text('Aucune playlist'), findsOneWidget);
    expect(find.text('Récemment ajoutés'), findsOneWidget);

    await tester.tap(find.text('Nouvelle'));
    await tester.pumpAndSettle();
    FilledButton createButton() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Créer'));
    expect(createButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(createButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Route');
    await tester.pump();
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    expect(find.text('Route'), findsOneWidget);
    expect(find.textContaining('Aucun morceau'), findsOneWidget);
  });

  testWidgets('menu : renommer, supprimer avec confirmation', (tester) async {
    final fakes = fakesWith(playlists: [FakePlaylist(1, 'Route', tracks)]);
    await pumpMelodixApp(tester, fakes);
    await openPlaylists(tester);

    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    expect(find.text('Dupliquer'), findsNothing);
    await tester.tap(find.text('Renommer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aube');
    await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
    await tester.pumpAndSettle();
    expect(find.text('Aube'), findsOneWidget);

    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer « Aube » ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(fakes.playlists.playlists, hasLength(1));

    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Aube'), findsNothing);
    expect(find.text('Aucune playlist'), findsOneWidget);
  });

  testWidgets('détail : lecture, glisser-déposer et retrait', (tester) async {
    final fakes = fakesWith(playlists: [FakePlaylist(1, 'Route', tracks)]);
    await pumpMelodixApp(tester, fakes);
    await openPlaylists(tester);
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();

    expect(find.text('PLAYLIST'), findsOneWidget);
    expect(find.text('3 morceaux • 9 min'), findsOneWidget);

    await tester.tap(find.text('Tout lire'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, tracks.first);

    // Glissement direct depuis la poignée : première ligne en dernier.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_indicator).first),
    );
    for (var step = 0; step < 40; step++) {
      await gesture.moveBy(const Offset(0, 4));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(fakes.playlists.titlesOf('Route'), [
      'Instant Crush',
      'One More Time',
      'Get Lucky',
    ]);

    await openRowActions(tester, 'One More Time');
    await tester.tap(find.text('Retirer de la playlist'));
    await tester.pumpAndSettle();
    expect(fakes.playlists.titlesOf('Route'), ['Instant Crush', 'Get Lucky']);
    expect(
      find.text('« One More Time » retiré de la playlist.'),
      findsOneWidget,
    );
  });

  testWidgets('supprimer depuis le détail ramène à la liste', (tester) async {
    final fakes = fakesWith(playlists: [FakePlaylist(1, 'Route')]);
    await pumpMelodixApp(tester, fakes);
    await openPlaylists(tester);
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(find.text('Playlist vide'), findsOneWidget);

    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(fakes.playlists.playlists, isEmpty);
    expect(find.text('Aucune playlist'), findsOneWidget);
  });

  testWidgets('ajout depuis la feuille : doublon signalé, ajouté quand même', (
    tester,
  ) async {
    final fakes = fakesWith(
      playlists: [
        FakePlaylist(1, 'Route', [tracks.first]),
      ],
    );
    await pumpMelodixApp(tester, fakes);

    await openRowActions(tester, 'Instant Crush');
    await tester.tap(find.text('Ajouter à une playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(fakes.playlists.titlesOf('Route'), ['Get Lucky', 'Instant Crush']);
    expect(find.text('1 morceau ajouté à « Route ».'), findsOneWidget);

    await openRowActions(tester, 'Get Lucky');
    await tester.tap(find.text('Ajouter à une playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '« Get Lucky » est déjà dans « Route ». L\'ajouter quand même ?',
      ),
      findsOneWidget,
    );
    expect(find.text('Ignorer les doublons'), findsNothing);
    await tester.tap(find.text('Ajouter quand même'));
    await tester.pumpAndSettle();
    expect(fakes.playlists.titlesOf('Route'), [
      'Get Lucky',
      'Instant Crush',
      'Get Lucky',
    ]);
  });

  testWidgets('ajout vers une nouvelle playlist', (tester) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);

    await openRowActions(tester, 'Get Lucky');
    await tester.tap(find.text('Ajouter à une playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Soir');
    await tester.pump();
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    expect(fakes.playlists.titlesOf('Soir'), ['Get Lucky']);
  });

  testWidgets('sélection multiple : appui long, barre, ignorer doublons', (
    tester,
  ) async {
    final fakes = fakesWith(
      playlists: [
        FakePlaylist(1, 'Route', [tracks.first]),
      ],
    );
    await pumpMelodixApp(tester, fakes);

    await tester.longPress(find.widgetWithText(ListTile, 'Get Lucky'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'One More Time'));
    await tester.pumpAndSettle();
    expect(find.byType(SelectionBar), findsOneWidget);
    expect(find.text('2 sélectionnés'), findsOneWidget);
    // Pendant la sélection, un appui ne lance pas la lecture.
    expect(fakes.audioHandler.info.currentTrack, isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(SelectionBar),
        matching: find.text('Playlists'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(
      find.text('1 morceau sur 2 est déjà dans « Route ».'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ignorer les doublons'));
    await tester.pumpAndSettle();

    expect(fakes.playlists.titlesOf('Route'), ['Get Lucky', 'One More Time']);
    expect(find.byType(SelectionBar), findsNothing);
  });

  testWidgets('sélection annulée par la croix ou par le retour', (
    tester,
  ) async {
    await pumpMelodixApp(tester, fakesWith());

    await tester.longPress(find.widgetWithText(ListTile, 'Get Lucky'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Annuler la sélection'));
    await tester.pumpAndSettle();
    expect(find.byType(SelectionBar), findsNothing);

    await tester.longPress(find.widgetWithText(ListTile, 'Get Lucky'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SelectionBar), findsNothing);
    expect(find.text('Get Lucky'), findsOneWidget);
  });

  testWidgets('« Récemment ajoutés » : derniers ajouts, lecture', (
    tester,
  ) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);
    await openPlaylists(tester);
    await tester.tap(find.text('Récemment ajoutés'));
    await tester.pumpAndSettle();

    expect(find.text('PLAYLIST AUTOMATIQUE'), findsOneWidget);
    await tester.tap(find.text('Tout lire'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, tracks.last);
  });

  testWidgets('erreurs : lecture et écriture signalées', (tester) async {
    final fakes = fakesWith(playlists: [FakePlaylist(1, 'Route')]);
    await pumpMelodixApp(tester, fakes);
    fakes.playlists.writeError = const DatabaseFailure('écriture');

    await openPlaylists(tester);
    await tester.tap(find.byTooltip('Options de la playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renommer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aube');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de modifier la playlist.'), findsOneWidget);

    fakes.playlists.readError = const DatabaseFailure('lecture');
    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(find.text('Une erreur est survenue.'), findsOneWidget);
  });
}
