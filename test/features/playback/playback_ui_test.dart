import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/widgets/playing_indicator.dart';
import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/features/playback/ui/mini_player.dart';
import 'package:melodix/features/playback/ui/now_playing_screen.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Get Lucky', artistName: 'Daft Punk', path: '/m/1.mp3'),
    buildTrack(id: 2, title: 'Instant Crush', path: '/m/2.mp3'),
    buildTrack(id: 3, title: 'Touch', path: '/m/3.mp3'),
  ];

  AppFakes fakesWith() =>
      AppFakes(library: FakeLibraryRepository(tracks: tracks));

  /// Bouton ⋮ de la ligne du morceau [title] dans la liste.
  Finder moreActionsOf(String title) => find.descendant(
    of: find.widgetWithText(ListTile, title),
    matching: find.byTooltip('Plus d\'actions'),
  );

  Future<void> openNowPlaying(WidgetTester tester) async {
    await tester.tap(find.byType(MiniPlayer));
    await tester.pumpAndSettle();
  }

  group('mini lecteur', () {
    testWidgets('masqué tant que rien n’est en lecture', (tester) async {
      await pumpMelodixApp(tester, fakesWith());

      expect(find.text('Ouvrir le lecteur'), findsNothing);
      expect(find.byTooltip('Pause'), findsNothing);
    });

    testWidgets('appui sur un morceau : lecture et mini lecteur', (
      tester,
    ) async {
      final fakes = fakesWith();
      await pumpMelodixApp(tester, fakes);

      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      expect(fakes.audioHandler.info.currentTrack!.id, 2);
      expect(fakes.audioHandler.info.queue, hasLength(3));
      expect(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.text('Instant Crush'),
        ),
        findsOneWidget,
      );
      expect(find.byType(PlayingIndicator), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.byTooltip('Pause'),
        ),
      );
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.status, PlaybackStatus.paused);

      await tester.tap(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.byTooltip('Suivant'),
        ),
      );
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.currentTrack!.id, 3);
    });

    testWidgets('fichier introuvable : message affiché', (tester) async {
      final fakes = fakesWith();
      fakes.player.failing.add('/m/1.mp3');
      await pumpMelodixApp(tester, fakes);

      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('« Get Lucky » est introuvable'),
        findsOneWidget,
      );
      expect(fakes.audioHandler.info.currentTrack!.id, 2);
    });
  });

  group('Now Playing', () {
    testWidgets('informations, commandes et modes', (tester) async {
      final fakes = fakesWith();
      await pumpMelodixApp(tester, fakes);
      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      await openNowPlaying(tester);

      expect(find.byType(NowPlayingScreen), findsOneWidget);
      expect(find.text('En cours de lecture'), findsOneWidget);
      expect(find.text('Daft Punk • Album'), findsOneWidget);
      expect(find.text('MP3 · 320 kbit/s'), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('-03:00'), findsOneWidget);

      await tester.tap(find.byTooltip('Aléatoire'));
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.shuffle, isTrue);

      await tester.tap(find.byTooltip('Répétition désactivée'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Répéter la file'), findsOneWidget);
      await tester.tap(find.byTooltip('Répéter la file'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.repeat_one), findsOneWidget);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Lecture'), findsOneWidget);

      await tester.tap(find.byTooltip('Suivant'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Précédent'));
      await tester.pumpAndSettle();
      expect(fakes.audioHandler.info.currentTrack!.title, 'Get Lucky');

      await tester.tap(find.text('-03:00'));
      await tester.pumpAndSettle();
      expect(find.text('03:00'), findsOneWidget);
    });

    testWidgets('paysage : deux colonnes, sans débordement', (tester) async {
      final fakes = fakesWith();
      await pumpMelodixApp(
        tester,
        fakes,
        logicalWidth: 915,
        logicalHeight: 412,
      );
      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      await openNowPlaying(tester);

      expect(tester.takeException(), isNull);
      final artwork = tester.getCenter(
        find.descendant(
          of: find.byType(NowPlayingScreen),
          matching: find.byIcon(Icons.music_note),
        ),
      );
      final controls = tester.getCenter(find.byTooltip('Pause'));
      expect(artwork.dx, lessThan(controls.dx));
      expect(find.byTooltip('Suivant'), findsOneWidget);
    });

    testWidgets('le curseur déplace la lecture', (tester) async {
      final fakes = fakesWith();
      await pumpMelodixApp(tester, fakes);
      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();
      await openNowPlaying(tester);

      final slider = find.byType(Slider);
      await tester.tapAt(tester.getCenter(slider));
      await tester.pumpAndSettle();

      expect(fakes.player.position.inSeconds, closeTo(90, 5));
    });

    testWidgets('fermer : bouton ou glissement vers le bas', (tester) async {
      await pumpMelodixApp(tester, fakesWith());
      await tester.tap(find.text('Get Lucky'));
      await tester.pumpAndSettle();

      await openNowPlaying(tester);
      await tester.tap(find.byTooltip('Fermer le lecteur'));
      await tester.pumpAndSettle();
      expect(find.byType(NowPlayingScreen), findsNothing);

      await openNowPlaying(tester);
      await tester.fling(
        find.text('Get Lucky').last,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.byType(NowPlayingScreen), findsNothing);
    });

    testWidgets('rien en lecture : état vide', (tester) async {
      await pumpMelodixApp(tester, fakesWith());
      final context = tester.element(find.byType(Scaffold).first);
      // Le Future de push ne se termine qu'à la fermeture : non attendu.
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NowPlayingScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rien en cours de lecture'), findsOneWidget);
    });
  });

  testWidgets('feuille d’actions : lire ensuite et ajouter à la fin', (
    tester,
  ) async {
    final fakes = fakesWith();
    await pumpMelodixApp(tester, fakes);
    await tester.tap(find.text('Get Lucky'));
    await tester.pumpAndSettle();

    await tester.tap(moreActionsOf('Touch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire ensuite'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sera lu ensuite'), findsOneWidget);

    await tester.tap(moreActionsOf('Instant Crush'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter à la fin'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ajouté à la file'), findsOneWidget);

    expect(fakes.audioHandler.info.queue.map((track) => track.id), [
      1,
      3,
      2,
      3,
      2,
    ]);
  });
}
