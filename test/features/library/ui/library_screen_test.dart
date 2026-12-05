import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/entities/setting_keys.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  FakeLibraryRepository sampleLibrary() => FakeLibraryRepository(
    tracks: [
      buildTrack(title: 'Get Lucky', artistName: 'Daft Punk'),
      buildTrack(id: 2, title: 'Sans tag', artistName: '', albumTitle: ''),
      buildTrack(id: 3, title: 'Disparu', isAvailable: false),
    ],
    albums: [buildAlbum(title: 'Random Access Memories', trackCount: 2)],
    artists: [buildArtist(name: 'Daft Punk', trackCount: 2)],
  );

  group('autorisation', () {
    testWidgets('explique puis demande l’accès ; accordé : bibliothèque', (
      tester,
    ) async {
      final fakes = AppFakes(
        permission: FakePermissionService(
          status: AudioPermissionStatus.denied,
          requestResult: AudioPermissionStatus.granted,
        ),
      );
      await pumpMelodixApp(tester, fakes);

      expect(find.text('Accédez à votre musique'), findsOneWidget);
      expect(find.textContaining('rien n\'est envoyé'), findsOneWidget);
      // Écran d'autorisation sans en-tête (ni menu, ni titre).
      expect(find.byTooltip('Ouvrir le menu'), findsNothing);
      expect(find.text('Melodix'), findsNothing);

      await tester.tap(find.text('Autoriser l\'accès'));
      await tester.pumpAndSettle();

      expect(fakes.permission.requestCalls, 1);
      expect(find.text('Morceaux'), findsOneWidget);
      expect(fakes.scanner.calls, 1);
      // Notification de lecture : demandée à l'ouverture de la bibliothèque.
      expect(fakes.permission.notificationRequests, 1);
    });

    testWidgets('refus : nouvelle explication et nouvelle demande possible', (
      tester,
    ) async {
      final fakes = AppFakes(
        permission: FakePermissionService(status: AudioPermissionStatus.denied),
      );
      await pumpMelodixApp(tester, fakes);

      await tester.tap(find.text('Autoriser l\'accès'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Sans cet accès'), findsOneWidget);
      expect(find.text('Autoriser l\'accès'), findsOneWidget);
    });

    testWidgets('refus définitif : redirection vers les réglages', (
      tester,
    ) async {
      final fakes = AppFakes(
        permission: FakePermissionService(
          status: AudioPermissionStatus.permanentlyDenied,
        ),
      );
      await pumpMelodixApp(tester, fakes);

      expect(find.textContaining('réglages de l\'application'), findsOneWidget);
      await tester.tap(find.text('Ouvrir les réglages'));
      await tester.pumpAndSettle();

      expect(fakes.permission.settingsCalls, 1);
    });

    testWidgets(
      'accès accordé depuis les réglages : pris en compte au retour',
      (tester) async {
        final fakes = AppFakes(
          permission: FakePermissionService(
            status: AudioPermissionStatus.permanentlyDenied,
          ),
        );
        await pumpMelodixApp(tester, fakes);

        fakes.permission.status = AudioPermissionStatus.granted;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(find.text('Morceaux'), findsOneWidget);
      },
    );

    testWidgets('erreur de permission : état d’erreur', (tester) async {
      final fakes = AppFakes()
        ..permission.statusError = const PermissionFailure('indisponible');
      await pumpMelodixApp(tester, fakes);

      expect(find.text('Une erreur est survenue.'), findsOneWidget);
    });
  });

  group('états de la liste', () {
    testWidgets('vide : explication pour ajouter de la musique', (
      tester,
    ) async {
      await pumpMelodixApp(tester, AppFakes());

      expect(find.text('Aucune musique trouvée'), findsWidgets);
      expect(find.textContaining('moins de 30 secondes'), findsWidgets);
      expect(find.text('Aucun morceau'), findsWidgets);
    });

    testWidgets('chargement : indicateur de progression', (tester) async {
      final library = FakeLibraryRepository()..neverEmitTracks = true;
      await pumpMelodixApp(tester, AppFakes(library: library), settle: false);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('scan en cours : progression dans la carte d’état', (
      tester,
    ) async {
      final scanner = FakeAudioScanner()..pending = Completer();
      await pumpMelodixApp(tester, AppFakes(scanner: scanner), settle: false);
      await tester.pump();

      expect(find.text('Recherche des fichiers audio…'), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      scanner.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('erreur : message et bouton Réessayer', (tester) async {
      final library = FakeLibraryRepository()
        ..error = const DatabaseFailure('lecture');
      await pumpMelodixApp(tester, AppFakes(library: library));

      expect(find.text('Une erreur est survenue.'), findsWidgets);
      expect(find.text('Réessayer'), findsWidgets);
    });

    testWidgets('échec du scan signalé dans la carte d’état', (tester) async {
      final scanner = FakeAudioScanner()
        ..error = const StorageFailure('stockage');
      await pumpMelodixApp(tester, AppFakes(scanner: scanner));

      expect(
        find.text('L\'analyse de la bibliothèque a échoué.'),
        findsOneWidget,
      );
    });

    testWidgets('données : morceaux, replis et fichiers indisponibles', (
      tester,
    ) async {
      final settings = FakeSettingsRepository({
        SettingKeys.libraryLastScanAt: DateTime(
          2026,
          12,
          1,
          9,
        ).millisecondsSinceEpoch.toString(),
      });
      addTearDown(settings.dispose);
      await pumpMelodixApp(
        tester,
        AppFakes(library: sampleLibrary(), settings: settings),
      );

      expect(find.text('Get Lucky'), findsOneWidget);
      expect(find.text('Daft Punk • Album'), findsOneWidget);
      expect(find.text('Artiste inconnu • Album inconnu'), findsOneWidget);
      expect(find.text('3:07'), findsWidgets);
      expect(find.text('3 morceaux'), findsWidgets);
      expect(find.byIcon(Icons.link_off), findsWidgets);
      // En-tête épuré : menu et recherche, sans titre.
      expect(find.byTooltip('Ouvrir le menu'), findsOneWidget);
      expect(find.byTooltip('Rechercher'), findsOneWidget);
      expect(find.text('Melodix'), findsNothing);

      // Le tiroir résume la bibliothèque.
      await tester.tap(find.byTooltip('Ouvrir le menu'));
      await tester.pumpAndSettle();
      expect(find.text('1 fichier indisponible'), findsOneWidget);
      expect(find.textContaining('Dernière analyse'), findsOneWidget);
    });
  });

  group('interactions', () {
    testWidgets('onglets Albums et Artistes, puis détails', (tester) async {
      await pumpMelodixApp(tester, AppFakes(library: sampleLibrary()));

      await tester.tap(find.text('Albums'));
      await tester.pumpAndSettle();
      expect(find.text('Random Access Memories'), findsOneWidget);
      expect(find.text('1 album'), findsOneWidget);

      await tester.tap(find.text('Random Access Memories'));
      await tester.pumpAndSettle();
      expect(find.text('Random Access Memories'), findsWidgets);
      expect(find.textContaining('2 morceaux'), findsOneWidget);

      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Artistes'));
      await tester.pumpAndSettle();
      expect(find.text('1 album · 2 morceaux'), findsOneWidget);

      await tester.tap(find.text('Daft Punk'));
      await tester.pumpAndSettle();
      expect(find.text('Get Lucky'), findsOneWidget);
    });

    testWidgets('le tri choisi est appliqué et persisté', (tester) async {
      final settings = FakeSettingsRepository();
      addTearDown(settings.dispose);
      await pumpMelodixApp(
        tester,
        AppFakes(library: sampleLibrary(), settings: settings),
      );

      await tester.tap(find.text('Titre'));
      await tester.pumpAndSettle();
      expect(find.text('Trier par'), findsOneWidget);

      await tester.tap(find.text('Durée'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Décroissant'));
      await tester.pumpAndSettle();

      expect(await settings.read(SettingKeys.trackSort), 'duration:desc');
    });

    testWidgets('analyse complète depuis le tiroir', (tester) async {
      final fakes = AppFakes(library: sampleLibrary());
      await pumpMelodixApp(tester, fakes);

      await tester.tap(find.byTooltip('Ouvrir le menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Analyse complète'));
      await tester.pumpAndSettle();

      expect(fakes.scanner.calls, 2);
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('paramètres depuis le tiroir, retour à l’accueil', (
      tester,
    ) async {
      await pumpMelodixApp(tester, AppFakes(library: sampleLibrary()));

      await tester.tap(find.byTooltip('Ouvrir le menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paramètres'));
      await tester.pumpAndSettle();
      expect(find.text('Thème'), findsOneWidget);

      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      expect(find.text('Get Lucky'), findsOneWidget);
    });
  });
}
