import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:melodix/features/library/controllers/track_selection_controller.dart';
import 'package:melodix/features/library/ui/widgets/selection_bar.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';

/// Glissements, actions Partager et Masquer, actions groupées (F9).
void main() {
  final tracks = [
    buildTrack(title: 'Get Lucky', path: '/m/a.mp3'),
    buildTrack(id: 2, title: 'One More Time', path: '/m/b.mp3'),
  ];

  AppFakes fakesWith(List<Track> tracks) =>
      AppFakes(library: FakeLibraryRepository(tracks: tracks));

  Finder row(String title) => find.widgetWithText(ListTile, title);

  Future<void> openActions(WidgetTester tester, String title) async {
    await tester.tap(
      find.descendant(
        of: row(title),
        matching: find.byTooltip('Plus d\'actions'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('glisser vers la droite : ajouté à la file, ligne en place', (
    tester,
  ) async {
    final fakes = fakesWith(tracks);
    await pumpMelodixApp(tester, fakes);

    await tester.drag(row('Get Lucky'), const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(fakes.audioHandler.info.queue, [tracks.first]);
    expect(find.text('« Get Lucky » ajouté à la file.'), findsOneWidget);
    expect(row('Get Lucky'), findsOneWidget);
  });

  testWidgets('glisser vers la gauche : favori, puis retiré', (tester) async {
    final fakes = fakesWith(tracks);
    await pumpMelodixApp(tester, fakes);

    await tester.drag(row('One More Time'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(fakes.favorites.ids, [2]);
    expect(find.text('« One More Time » ajouté aux favoris.'), findsOneWidget);

    await tester.drag(row('One More Time'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(fakes.favorites.ids, isEmpty);
    expect(find.text('« One More Time » retiré des favoris.'), findsOneWidget);
  });

  testWidgets('feuille : partager le fichier, échec signalé', (tester) async {
    final fakes = fakesWith(tracks);
    await pumpMelodixApp(tester, fakes);

    await openActions(tester, 'Get Lucky');
    await tester.tap(find.text('Partager'));
    await tester.pumpAndSettle();
    expect(fakes.share.shared, ['/m/a.mp3']);

    fakes.share.error = const StorageFailure('Fichier introuvable');
    await openActions(tester, 'Get Lucky');
    await tester.tap(find.text('Partager'));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de partager ce fichier.'), findsOneWidget);
  });

  testWidgets('feuille : masquer, puis annuler', (tester) async {
    final fakes = fakesWith(tracks);
    final library = fakes.library as FakeLibraryRepository;
    await pumpMelodixApp(tester, fakes);

    await openActions(tester, 'Get Lucky');
    await tester.ensureVisible(find.text('Masquer de la bibliothèque'));
    await tester.tap(find.text('Masquer de la bibliothèque'));
    await tester.pumpAndSettle();
    expect(library.hiddenIds, {1});
    expect(find.text('« Get Lucky » masqué.'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(library.hiddenIds, isEmpty);
  });

  testWidgets('masquage en échec : erreur signalée', (tester) async {
    final fakes = fakesWith(tracks);
    (fakes.library as FakeLibraryRepository).hideError = const DatabaseFailure(
      'disque plein',
    );
    await pumpMelodixApp(tester, fakes);

    await openActions(tester, 'Get Lucky');
    await tester.ensureVisible(find.text('Masquer de la bibliothèque'));
    await tester.tap(find.text('Masquer de la bibliothèque'));
    await tester.pumpAndSettle();
    expect(find.text('Une erreur est survenue.'), findsOneWidget);
  });

  group('suppression depuis la feuille', () {
    Future<AppFakes> confirmDelete(
      WidgetTester tester, {
      bool confirm = true,
      void Function(AppFakes fakes)? setUp,
    }) async {
      final fakes = fakesWith(tracks);
      setUp?.call(fakes);
      await pumpMelodixApp(tester, fakes);
      await tester.tap(row('Get Lucky'));
      await tester.pumpAndSettle();
      await openActions(tester, 'One More Time');
      await tester.ensureVisible(find.text('Supprimer'));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(
        find.text('Supprimer définitivement « One More Time » ?'),
        findsOneWidget,
      );
      await tester.tap(
        confirm
            ? find.widgetWithText(FilledButton, 'Supprimer')
            : find.text('Annuler'),
      );
      await tester.pumpAndSettle();
      return fakes;
    }

    testWidgets('confirmé : fichier supprimé, retiré de la file', (
      tester,
    ) async {
      final fakes = await confirmDelete(tester);

      expect(fakes.deletion.deleted, ['/m/b.mp3']);
      expect((fakes.library as FakeLibraryRepository).deletedPaths, [
        '/m/b.mp3',
      ]);
      expect(fakes.audioHandler.info.queue, [tracks.first]);
      expect(find.text('« One More Time » supprimé.'), findsOneWidget);
    });

    testWidgets('annulé : rien n’est supprimé', (tester) async {
      final fakes = await confirmDelete(tester, confirm: false);

      expect(fakes.deletion.deleted, isEmpty);
      expect(fakes.audioHandler.info.queue, tracks);
    });

    testWidgets('refusé par le système : rien ne change', (tester) async {
      final fakes = await confirmDelete(
        tester,
        setUp: (fakes) => fakes.deletion.accept = false,
      );

      expect((fakes.library as FakeLibraryRepository).deletedPaths, isEmpty);
      expect(fakes.audioHandler.info.queue, tracks);
      expect(find.text('« One More Time » supprimé.'), findsNothing);
    });

    testWidgets('échec : erreur signalée', (tester) async {
      await confirmDelete(
        tester,
        setUp: (fakes) =>
            fakes.deletion.error = const StorageFailure('Fichier absent'),
      );

      expect(find.text('Impossible de supprimer ce fichier.'), findsOneWidget);
    });
  });

  group('actions groupées sur 100 morceaux', () {
    final hundred = [
      for (var id = 1; id <= 100; id++)
        buildTrack(id: id, title: 'Morceau $id', path: '/m/$id.mp3'),
    ];

    Future<AppFakes> selectAll(WidgetTester tester) async {
      final fakes = fakesWith(hundred);
      await pumpMelodixApp(tester, fakes);
      // Premier morceau par appui long, les 99 autres par le contrôleur.
      await tester.longPress(row('Morceau 1'));
      await tester.pumpAndSettle();
      final selection = ProviderScope.containerOf(
        tester.element(find.byType(SelectionBar)),
      ).read(trackSelectionProvider.notifier);
      for (final track in hundred.skip(1)) {
        selection.toggle(track);
      }
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(SelectionBar),
          matching: find.text('100'),
        ),
        findsOneWidget,
      );
      return fakes;
    }

    testWidgets('lire ensuite puis ajouter à la file', (tester) async {
      final fakes = await selectAll(tester);

      await tester.tap(find.byTooltip('Lire ensuite'));
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.queue, hundred);
      expect(find.text('100 morceaux seront lus ensuite.'), findsOneWidget);
      expect(find.byType(SelectionBar), findsNothing);
    });

    testWidgets('ajouter à la fin de la file', (tester) async {
      final fakes = await selectAll(tester);

      await tester.tap(find.byTooltip('Ajouter à la fin'));
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.queue, hasLength(100));
      expect(find.text('100 morceaux ajoutés à la file.'), findsOneWidget);
    });

    testWidgets('favoris : tous ajoutés', (tester) async {
      final fakes = await selectAll(tester);

      await tester.tap(find.byTooltip('Favoris'));
      await tester.pumpAndSettle();
      expect(fakes.favorites.ids, hasLength(100));
      expect(find.text('100 morceaux ajoutés aux favoris.'), findsOneWidget);
    });

    testWidgets('favoris en échec : erreur signalée', (tester) async {
      final fakes = await selectAll(tester);
      fakes.favorites.writeError = const DatabaseFailure('disque plein');

      await tester.tap(find.byTooltip('Favoris'));
      await tester.pumpAndSettle();
      expect(find.text('Impossible de modifier les favoris.'), findsOneWidget);
    });

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(SelectionBar),
          matching: find.byTooltip("Plus d'actions"),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('masquer', (tester) async {
      final fakes = await selectAll(tester);

      await openMenu(tester);
      await tester.tap(find.text('Masquer de la bibliothèque'));
      await tester.pumpAndSettle();
      expect(
        (fakes.library as FakeLibraryRepository).hiddenIds,
        hasLength(100),
      );
      expect(find.text('100 morceaux masqués.'), findsOneWidget);
      expect(find.byType(SelectionBar), findsNothing);
    });

    testWidgets('supprimer : une confirmation, 100 fichiers supprimés', (
      tester,
    ) async {
      final fakes = await selectAll(tester);

      await openMenu(tester);
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(
        find.text('Supprimer définitivement 100 morceaux ?'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await tester.pumpAndSettle();

      expect(fakes.deletion.deleted, hasLength(100));
      expect(
        (fakes.library as FakeLibraryRepository).deletedPaths,
        hasLength(100),
      );
      expect(find.text('100 morceaux supprimés.'), findsOneWidget);
      expect(find.byType(SelectionBar), findsNothing);
    });

    testWidgets('supprimer puis annuler : sélection conservée', (tester) async {
      final fakes = await selectAll(tester);

      await openMenu(tester);
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      expect(fakes.deletion.deleted, isEmpty);
      expect(find.byType(SelectionBar), findsOneWidget);
    });

    testWidgets('écran étroit : barre sans débordement', (tester) async {
      final fakes = fakesWith(hundred);
      await pumpMelodixApp(tester, fakes, logicalWidth: 360);
      await tester.longPress(row('Morceau 1'));
      await tester.pumpAndSettle();
      expect(find.byType(SelectionBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
