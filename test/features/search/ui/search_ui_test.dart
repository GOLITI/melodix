import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/track_filter.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/library_fakes.dart';
import '../../../helpers/search_fakes.dart';

void main() {
  final tracks = [
    buildTrack(
      title: 'Été indien',
      artistName: 'Joe Dassin',
      genre: 'Chanson',
      year: 1975,
      path: '/m/fr/ete.mp3',
    ),
    buildTrack(
      id: 2,
      title: 'Get Lucky',
      artistName: 'Daft Punk',
      albumId: 2,
      genre: 'Electro',
      path: '/m/electro/get.mp3',
    ),
  ];
  final albums = [buildAlbum(title: 'Discovery')];
  final artists = [buildArtist(name: 'Daft Punk')];

  AppFakes fakesWith({
    List<String> history = const [],
    FakeSettingsRepository? settings,
  }) => AppFakes(
    settings: settings,
    library: FakeLibraryRepository(
      tracks: tracks,
      albums: albums,
      artists: artists,
    ),
    search: FakeSearchRepository(
      tracks: tracks,
      albums: albums,
      artists: artists,
      history: history,
    ),
  );

  Future<void> openSearch(WidgetTester tester, AppFakes fakes) async {
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  testWidgets('la loupe est à droite de l’en-tête, à l’opposé du menu', (
    tester,
  ) async {
    await pumpMelodixApp(tester, fakesWith());

    final menu = tester.getCenter(find.byTooltip('Ouvrir le menu'));
    final search = tester.getCenter(find.byTooltip('Rechercher'));
    expect(search.dx, greaterThan(300));
    expect(menu.dx, lessThan(100));
  });

  testWidgets('saisie : résultats regroupés après le délai, « ete » → Été', (
    tester,
  ) async {
    final fakes = fakesWith();
    await openSearch(tester, fakes);
    expect(find.text('Recherchez dans votre musique'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'e');
    await tester.enterText(find.byType(TextField), 'et');
    await tester.enterText(find.byType(TextField), 'ete');
    await tester.pump(const Duration(milliseconds: 100));
    expect(fakes.search.queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(fakes.search.queries, ['ete']);
    expect(find.text('Été indien'), findsOneWidget);
    expect(find.text('Tous (1)'), findsOneWidget);
    expect(find.text('Morceaux (1)'), findsOneWidget);

    await tester.tap(find.text('Été indien'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, tracks.first);
    expect(fakes.search.history, ['ete']);
  });

  testWidgets('puces de catégorie et navigation vers un artiste', (
    tester,
  ) async {
    final fakes = fakesWith();
    await openSearch(tester, fakes);
    await type(tester, 'daft');

    expect(find.text('ARTISTES'), findsOneWidget);
    expect(find.text('MORCEAUX'), findsOneWidget);

    await tester.tap(find.text('Morceaux (1)'));
    await tester.pumpAndSettle();
    expect(find.text('ARTISTES'), findsNothing);

    await tester.ensureVisible(find.text('Artistes (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artistes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('MORCEAUX'), findsNothing);
    await tester.tap(find.text('Daft Punk'));
    await tester.pumpAndSettle();

    expect(find.text('Get Lucky'), findsOneWidget);
    expect(fakes.search.history, ['daft']);
  });

  testWidgets('albums trouvés : cartes sans débordement (360 points)', (
    tester,
  ) async {
    await pumpMelodixApp(
      tester,
      fakesWith(),
      logicalWidth: 360,
      logicalHeight: 800,
    );
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    await type(tester, 'disc');

    expect(find.text('ALBUMS'), findsOneWidget);
    expect(find.text('Discovery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('aucun résultat, puis effacer la saisie', (tester) async {
    await openSearch(tester, fakesWith());
    await type(tester, 'zzz');

    expect(find.text('Aucun résultat pour « zzz »'), findsOneWidget);

    await tester.tap(find.byTooltip('Effacer'));
    await tester.pumpAndSettle();
    expect(find.text('Recherchez dans votre musique'), findsOneWidget);
  });

  testWidgets('recherches récentes : relancer, supprimer, tout effacer', (
    tester,
  ) async {
    final fakes = fakesWith(history: ['daft', 'ete']);
    await openSearch(tester, fakes);

    expect(find.text('RECHERCHES RÉCENTES'), findsOneWidget);
    await tester.tap(find.text('daft'));
    await tester.pumpAndSettle();
    expect(find.text('Get Lucky'), findsOneWidget);

    await tester.tap(find.byTooltip('Effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("Supprimer de l'historique").first);
    await tester.pumpAndSettle();
    expect(fakes.search.history, ['ete']);

    await tester.tap(find.text('Tout effacer'));
    await tester.pumpAndSettle();
    expect(fakes.search.history, isEmpty);
    expect(find.text('Recherchez dans votre musique'), findsOneWidget);
  });

  testWidgets('filtres : appliqués, persistés, pastille et réinitialisation', (
    tester,
  ) async {
    final settings = FakeSettingsRepository();
    addTearDown(settings.dispose);
    await pumpMelodixApp(tester, fakesWith(settings: settings));

    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Electro'));
    await tester.tap(find.text('Plus de 6 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Toutes'));
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    expect(
      TrackFilter.fromStorageValue(
        await settings.read(SettingKeys.trackFilter),
      ),
      const TrackFilter(genres: {'Electro'}),
    );
    expect(find.text('Get Lucky'), findsOneWidget);
    expect(find.text('Été indien'), findsNothing);
    expect(find.text('1'), findsOneWidget);

    // Aucun morceau : message et réinitialisation.
    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Electro'));
    await tester.tap(find.widgetWithText(FilterChip, 'fr'));
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun morceau ne correspond aux filtres.'), findsNothing);

    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();
    // Genre Chanson, mais dossier « electro » seulement : aucun morceau.
    await tester.tap(find.widgetWithText(FilterChip, 'Chanson'));
    await tester.tap(find.widgetWithText(FilterChip, 'fr'));
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'electro'));
    await tester.tap(find.widgetWithText(FilterChip, 'electro'));
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(
      find.text('Aucun morceau ne correspond aux filtres.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Réinitialiser'));
    await tester.pumpAndSettle();
    expect(find.text('Été indien'), findsOneWidget);
    expect(find.text('Get Lucky'), findsOneWidget);
  });

  testWidgets('filtres restaurés au redémarrage et appliqués à la recherche', (
    tester,
  ) async {
    final settings = FakeSettingsRepository({
      SettingKeys.trackFilter: const TrackFilter(genres: {'Chanson'})
          .toStorageValue(),
    });
    addTearDown(settings.dispose);
    final fakes = fakesWith(settings: settings);
    await pumpMelodixApp(tester, fakes);

    expect(find.text('Été indien'), findsOneWidget);
    expect(find.text('Get Lucky'), findsNothing);

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    await type(tester, 'get');
    expect(find.text('Aucun résultat pour « get »'), findsOneWidget);
    expect(
      find.text('Des filtres sont actifs : essayez de les retirer.'),
      findsOneWidget,
    );
  });
}
