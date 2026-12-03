import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Get Lucky', artistName: 'Daft Punk', path: '/m/a.mp3'),
    buildTrack(id: 2, title: 'Mémo vocal', path: '/m/b.m4a'),
  ];

  Future<FakeLibraryRepository> openHiddenTracks(
    WidgetTester tester, {
    Set<int> hidden = const {},
    Failure? error,
  }) async {
    final library = FakeLibraryRepository(tracks: tracks)
      ..hiddenIds.addAll(hidden);
    await pumpMelodixApp(tester, AppFakes(library: library));
    library.error = error;
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morceaux masqués'));
    await tester.pumpAndSettle();
    return library;
  }

  testWidgets('aucun morceau masqué : état vide', (tester) async {
    await openHiddenTracks(tester);

    expect(find.text('Aucun morceau masqué'), findsOneWidget);
  });

  testWidgets('réafficher un morceau masqué', (tester) async {
    final library = await openHiddenTracks(tester, hidden: {2});

    expect(find.text('Mémo vocal'), findsOneWidget);
    expect(find.text('Get Lucky'), findsNothing);

    await tester.tap(find.text('Réafficher'));
    await tester.pumpAndSettle();
    expect(library.hiddenIds, isEmpty);
    expect(find.text('« Mémo vocal » réaffiché.'), findsOneWidget);
    expect(find.text('Aucun morceau masqué'), findsOneWidget);
  });

  testWidgets('réaffichage en échec : erreur signalée', (tester) async {
    final library = await openHiddenTracks(tester, hidden: {2});
    library.hideError = const DatabaseFailure('disque plein');

    await tester.tap(find.text('Réafficher'));
    await tester.pumpAndSettle();
    expect(library.hiddenIds, {2});
    expect(find.text('Une erreur est survenue.'), findsOneWidget);
  });

  testWidgets('lecture en échec : état d’erreur', (tester) async {
    await openHiddenTracks(
      tester,
      error: const DatabaseFailure('base illisible'),
    );

    expect(find.text('Réessayer'), findsOneWidget);
  });
}
