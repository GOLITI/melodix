import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/play_history.dart';
import 'package:melodix/domain/entities/track.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/history_fakes.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Été indien', artistName: 'Joe Dassin', path: '/m/a.mp3'),
    buildTrack(
      id: 2,
      title: 'Get Lucky',
      artistName: 'Daft Punk',
      path: '/m/b.mp3',
    ),
    buildTrack(id: 3, title: 'Hier encore', path: '/m/c.mp3'),
  ];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  PlayHistoryEntry entry(int id, Track track, DateTime at) => PlayHistoryEntry(
    id: id,
    track: track,
    playedAt: at,
    listened: const Duration(seconds: 40),
    completed: true,
  );

  List<PlayHistoryEntry> sample() => [
    entry(1, tracks[0], today.add(const Duration(hours: 9, minutes: 5))),
    entry(2, tracks[1], today.add(const Duration(hours: 8))),
    entry(3, tracks[2], today.subtract(const Duration(hours: 2))),
    entry(4, tracks[1], DateTime(2020, 3, 14, 18, 30)),
  ];

  AppFakes fakesWith(List<PlayHistoryEntry> entries) => AppFakes(
    library: FakeLibraryRepository(tracks: tracks),
    history: FakeHistoryRepository(entries: entries),
  );

  Future<void> openHistory(WidgetTester tester, AppFakes fakes) async {
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
  }

  testWidgets('historique vide : message explicite, aucun menu', (
    tester,
  ) async {
    await openHistory(tester, fakesWith(const []));

    expect(find.text('Aucune écoute pour l\'instant'), findsOneWidget);
    expect(find.byTooltip('Options de l\'historique'), findsNothing);
  });

  testWidgets('groupé par jour avec l’heure ; toucher relance le morceau', (
    tester,
  ) async {
    final fakes = fakesWith(sample());
    await openHistory(tester, fakes);

    expect(find.text('AUJOURD\'HUI'), findsOneWidget);
    expect(find.text('HIER'), findsOneWidget);
    expect(find.textContaining('2020'), findsOneWidget);
    expect(find.text('09:05 • Joe Dassin'), findsOneWidget);
    expect(find.text('Get Lucky'), findsNWidgets(2));

    await tester.tap(find.text('Hier encore'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, tracks[2]);
    expect(fakes.audioHandler.info.queue, [tracks[2]]);
  });

  testWidgets('glisser supprime une écoute, « Annuler » la restaure', (
    tester,
  ) async {
    final fakes = fakesWith(sample());
    await openHistory(tester, fakes);

    await tester.drag(find.text('Été indien'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Été indien'), findsNothing);
    expect(fakes.history.entries.map((e) => e.id), [2, 3, 4]);
    expect(find.text('« Été indien » retiré de l\'historique'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Été indien'), findsOneWidget);
    expect(fakes.history.entries.map((e) => e.id), [1, 2, 3, 4]);
  });

  testWidgets('suppression en échec : écoute réaffichée, erreur signalée', (
    tester,
  ) async {
    final fakes = fakesWith(sample());
    await openHistory(tester, fakes);
    fakes.history.writeError = const DatabaseFailure('disque plein');

    await tester.drag(find.text('Été indien'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Été indien'), findsOneWidget);
    expect(find.text('Une erreur est survenue.'), findsOneWidget);
  });

  testWidgets('tout effacer après confirmation', (tester) async {
    final fakes = fakesWith(sample());
    await openHistory(tester, fakes);

    Future<void> openClear() async {
      await tester.tap(find.byTooltip('Options de l\'historique'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Effacer l\'historique'));
      await tester.pumpAndSettle();
    }

    await openClear();
    expect(find.text('Effacer l\'historique ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(fakes.history.entries, hasLength(4));

    await openClear();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Effacer l\'historique'),
    );
    await tester.pumpAndSettle();
    expect(fakes.history.entries, isEmpty);
    expect(find.text('Historique effacé'), findsOneWidget);
    expect(find.text('Aucune écoute pour l\'instant'), findsOneWidget);
  });

  testWidgets('erreur de lecture : état d’erreur', (tester) async {
    final fakes = fakesWith(sample());
    fakes.history.readError = const DatabaseFailure('base illisible');
    await openHistory(tester, fakes);

    expect(find.text('Réessayer'), findsOneWidget);
  });

  group('playlists système', () {
    Future<void> openPlaylist(
      WidgetTester tester,
      AppFakes fakes,
      String name,
    ) async {
      await pumpMelodixApp(tester, fakes);
      await tester.tap(find.byTooltip('Ouvrir le menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Playlists'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    testWidgets('« Récemment écoutés » : morceaux distincts, lecture', (
      tester,
    ) async {
      final fakes = fakesWith(sample());
      await openPlaylist(tester, fakes, 'Récemment écoutés');

      expect(find.text('PLAYLIST AUTOMATIQUE'), findsOneWidget);
      expect(find.text('Get Lucky'), findsOneWidget);
      expect(find.text('3 morceaux • 9 min'), findsOneWidget);

      await tester.tap(find.text('Tout lire'));
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.queue, [tracks[0], tracks[1], tracks[2]]);
    });

    testWidgets('« Plus écoutés » : nombre d’écoutes affiché', (tester) async {
      await openPlaylist(tester, fakesWith(sample()), 'Plus écoutés');

      expect(find.text('2 écoutes • Daft Punk'), findsOneWidget);
      expect(find.text('1 écoute • Joe Dassin'), findsOneWidget);
    });

    testWidgets('playlists système vides', (tester) async {
      await openPlaylist(tester, fakesWith(const []), 'Plus écoutés');
      expect(find.text('Aucun morceau écouté pour l\'instant'), findsOneWidget);

      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Récemment écoutés'));
      await tester.pumpAndSettle();
      expect(find.text('Aucun morceau écouté pour l\'instant'), findsOneWidget);
    });
  });
}
