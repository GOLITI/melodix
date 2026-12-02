import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/features/favorites/ui/favorite_button.dart';
import 'package:melodix/features/playback/ui/mini_player.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/favorites_fakes.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  final getLucky = buildTrack(
    title: 'Get Lucky',
    artistName: 'Daft Punk',
    path: '/m/1.mp3',
  );
  final instantCrush = buildTrack(
    id: 2,
    title: 'Instant Crush',
    albumId: 2,
    path: '/m/2.mp3',
  );

  AppFakes fakesWith({List<int> favoriteIds = const []}) {
    final tracks = [getLucky, instantCrush];
    return AppFakes(
      library: FakeLibraryRepository(tracks: tracks),
      favorites: FakeFavoritesRepository(
        tracks: [
          for (final track in tracks)
            if (favoriteIds.contains(track.id)) track,
        ],
      ),
    );
  }

  Future<void> openFavorites(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
  }

  /// Cœur de la ligne de [title].
  Finder heartOf(String title) => find.descendant(
    of: find.widgetWithText(ListTile, title),
    matching: find.byType(FavoriteButton),
  );

  bool isSelected(WidgetTester tester, Finder heart) => tester
      .widget<IconButton>(
        find.descendant(of: heart, matching: find.byType(IconButton)),
      )
      .isSelected!;

  testWidgets('écran vide : explication', (tester) async {
    await pumpMelodixApp(tester, fakesWith());
    await openFavorites(tester);

    expect(find.text('Aucun favori'), findsOneWidget);
    expect(find.textContaining('Touchez ♡'), findsOneWidget);
  });

  testWidgets('carte Coup de cœur, tout lire et aléatoire', (tester) async {
    final fakes = fakesWith(favoriteIds: [1, 2]);
    await pumpMelodixApp(tester, fakes);
    await openFavorites(tester);

    expect(find.text('COUP DE CŒUR'), findsOneWidget);
    expect(find.text('Morceaux favoris'), findsOneWidget);
    expect(find.text('2 morceaux • 6 min'), findsOneWidget);

    await tester.tap(find.text('Tout lire'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, getLucky);
    expect(fakes.audioHandler.info.shuffle, isFalse);

    await tester.tap(find.text('Aléatoire'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.shuffle, isTrue);
    expect(fakes.audioHandler.info.queue, hasLength(2));

    // Le titre peut aussi figurer dans le mini lecteur : on vise la ligne.
    await tester.tap(find.widgetWithText(ListTile, 'Instant Crush'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, instantCrush);
  });

  testWidgets('un cœur change partout en même temps', (tester) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.text('Get Lucky'));
    await tester.pumpAndSettle();
    final miniHeart = find.descendant(
      of: find.byType(MiniPlayer),
      matching: find.byType(FavoriteButton),
    );
    expect(isSelected(tester, heartOf('Get Lucky')), isFalse);
    expect(isSelected(tester, miniHeart), isFalse);

    await tester.tap(heartOf('Get Lucky'));
    await tester.pumpAndSettle();

    expect(fakes.favorites.ids, [1]);
    expect(isSelected(tester, heartOf('Get Lucky')), isTrue);
    expect(isSelected(tester, miniHeart), isTrue);

    // Now Playing reflète l'état, et le retrait se propage à la liste.
    await tester.tap(find.byType(MiniPlayer));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retirer des favoris'));
    await tester.pumpAndSettle();
    expect(fakes.favorites.ids, isEmpty);
    await tester.tap(find.byTooltip('Fermer le lecteur'));
    await tester.pumpAndSettle();
    expect(isSelected(tester, heartOf('Get Lucky')), isFalse);
  });

  testWidgets('favori depuis la feuille d’actions, confirmation', (
    tester,
  ) async {
    final fakes = fakesWith(favoriteIds: [2]);
    await pumpMelodixApp(tester, fakes);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Get Lucky'),
        matching: find.byTooltip("Plus d'actions"),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter aux favoris'));
    await tester.pumpAndSettle();

    expect(fakes.favorites.ids, [1, 2]);
    expect(find.text('« Get Lucky » ajouté aux favoris.'), findsOneWidget);

    // Depuis l'écran Favoris, l'action devient « Retirer ».
    await openFavorites(tester);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Instant Crush'),
        matching: find.byTooltip("Plus d'actions"),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer des favoris'));
    await tester.pumpAndSettle();

    expect(fakes.favorites.ids, [1]);
    expect(find.text('Instant Crush'), findsNothing);
  });

  testWidgets('échec d’écriture : message, état inchangé', (tester) async {
    final fakes = fakesWith()
      ..favorites.writeError = const DatabaseFailure('écriture');
    await pumpMelodixApp(tester, fakes);

    await tester.tap(heartOf('Get Lucky'));
    await tester.pumpAndSettle();

    expect(find.text('Impossible de modifier les favoris.'), findsOneWidget);
    expect(isSelected(tester, heartOf('Get Lucky')), isFalse);
  });

  testWidgets('erreur de lecture : état d’erreur', (tester) async {
    final fakes = fakesWith()
      ..favorites.readError = const DatabaseFailure('lecture');
    await pumpMelodixApp(tester, fakes);
    await openFavorites(tester);

    expect(find.text('Une erreur est survenue.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
