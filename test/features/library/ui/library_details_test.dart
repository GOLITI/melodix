import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/routing/app_router.dart';
import 'package:melodix/core/routing/app_routes.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  FakeLibraryRepository library() => FakeLibraryRepository(
    tracks: [
      buildTrack(
        title: 'Face B',
        trackNumber: 1,
        discNumber: 2,
        genre: 'Électro',
      ),
      buildTrack(id: 2, title: 'Ouverture', trackNumber: 1, discNumber: 1),
      buildTrack(
        id: 3,
        title: 'Duo',
        artistId: 2,
        artistName: 'Invité',
        trackNumber: 2,
        discNumber: 1,
      ),
    ],
    albums: [buildAlbum(title: 'Double album', trackCount: 3)],
    artists: [
      buildArtist(trackCount: 2),
      buildArtist(id: 2, name: 'Invité'),
    ],
  );

  Future<void> open(
    WidgetTester tester,
    AppFakes fakes,
    String location,
  ) async {
    await pumpMelodixApp(tester, fakes);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  group('détail d’album', () {
    testWidgets('informations et pistes groupées par disque', (tester) async {
      await open(tester, AppFakes(library: library()), AppRoutes.album(1));

      expect(find.text('Double album'), findsWidgets);
      expect(find.text('Artiste'), findsWidgets);
      expect(
        find.textContaining('2013 · Électro · 3 morceaux'),
        findsOneWidget,
      );
      expect(find.text('Disque 1'), findsOneWidget);
      expect(find.text('Disque 2'), findsOneWidget);
      expect(find.text('01'), findsNWidgets(2));
      expect(find.text('MP3 · 320 kbit/s · Invité'), findsOneWidget);

      await tester.tap(find.text('Artiste').first);
      await tester.pumpAndSettle();
      expect(find.text('Face B'), findsOneWidget);
    });

    testWidgets('actions : informations, sans « Aller à l’album »', (
      tester,
    ) async {
      await open(tester, AppFakes(library: library()), AppRoutes.album(1));

      await tester.tap(find.byTooltip('Plus d\'actions').first);
      await tester.pumpAndSettle();

      expect(find.text('Aller à l\'album'), findsNothing);
      expect(find.text('Aller à l\'artiste'), findsOneWidget);

      await tester.tap(find.text('Informations'));
      await tester.pumpAndSettle();
      // La feuille s'ouvre à 60 % : on la fait défiler jusqu'au format.
      await tester.drag(find.text('Durée'), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Format'), findsOneWidget);
      expect(find.text('320 kbit/s'), findsOneWidget);
    });

    testWidgets('album introuvable', (tester) async {
      await open(tester, AppFakes(library: library()), AppRoutes.album(42));

      expect(
        find.text('Cet album n\'est plus dans la bibliothèque.'),
        findsOneWidget,
      );
    });

    testWidgets('identifiant invalide : introuvable', (tester) async {
      await open(tester, AppFakes(library: library()), '/library/album/abc');

      expect(
        find.text('Cet album n\'est plus dans la bibliothèque.'),
        findsOneWidget,
      );
    });

    testWidgets('erreur', (tester) async {
      final repository = library()..error = const DatabaseFailure('lecture');
      await open(tester, AppFakes(library: repository), AppRoutes.album(1));

      expect(find.text('Une erreur est survenue.'), findsWidgets);
    });
  });

  group('détail d’artiste', () {
    testWidgets('albums et morceaux de l’artiste', (tester) async {
      await open(tester, AppFakes(library: library()), AppRoutes.artist(1));

      expect(find.text('Double album'), findsOneWidget);
      expect(find.text('Face B'), findsOneWidget);
      expect(find.text('Ouverture'), findsOneWidget);
      expect(find.text('Duo'), findsNothing);

      await tester.tap(find.byTooltip('Plus d\'actions').first);
      await tester.pumpAndSettle();
      expect(find.text('Aller à l\'artiste'), findsNothing);

      await tester.tap(find.text('Aller à l\'album'));
      await tester.pumpAndSettle();
      expect(find.text('Disque 1'), findsOneWidget);
    });

    testWidgets('artiste introuvable et erreur', (tester) async {
      await open(tester, AppFakes(library: library()), AppRoutes.artist(42));
      expect(
        find.text('Cet artiste n\'est plus dans la bibliothèque.'),
        findsOneWidget,
      );

      final failing = library()..error = const DatabaseFailure('lecture');
      await open(tester, AppFakes(library: failing), AppRoutes.artist(1));
      expect(find.text('Une erreur est survenue.'), findsWidgets);
    });
  });
}
