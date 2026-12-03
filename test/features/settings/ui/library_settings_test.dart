import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/features/settings/ui/excluded_folders_screen.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_settings_repository.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Alpha', path: '/storage/emulated/0/Music/a.mp3'),
    buildTrack(
      id: 2,
      title: 'Note vocale',
      path: '/storage/emulated/0/WhatsApp/Voice/n.opus',
    ),
  ];

  AppFakes fakesWith({FakeSettingsRepository? settings}) => AppFakes(
    library: FakeLibraryRepository(tracks: tracks),
    settings: settings,
  );

  Future<void> openSettings(
    WidgetTester tester,
    AppFakes fakes, {
    double width = 412,
    double height = 915,
  }) async {
    await pumpMelodixApp(
      tester,
      fakes,
      logicalWidth: width,
      logicalHeight: height,
    );
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Paramètres'),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Fait défiler les paramètres jusqu'à [finder] puis le touche.
  Future<void> showInSettings(WidgetTester tester, Finder finder) async {
    await tester.dragUntilVisible(
      finder,
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await showInSettings(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('durée minimale : enregistrée puis analyse complète', (
    tester,
  ) async {
    final fakes = fakesWith();
    await openSettings(tester, fakes);
    expect(find.text('Durée minimale des morceaux'), findsOneWidget);
    SegmentedButton<Duration> segments() =>
        tester.widget(find.byType(SegmentedButton<Duration>));
    expect(segments().selected, {const Duration(seconds: 30)});

    final callsBefore = fakes.scanner.calls;
    await tapVisible(tester, find.text('Aucune'));
    expect(
      await fakes.settings.read(SettingKeys.libraryMinDurationSeconds),
      '0',
    );
    expect(segments().selected, {Duration.zero});
    expect(fakes.scanner.calls, callsBefore + 1);
  });

  testWidgets('dossiers exclus : ajout parmi les dossiers, puis retrait', (
    tester,
  ) async {
    final fakes = fakesWith();
    await openSettings(tester, fakes);
    expect(find.text('Aucun'), findsOneWidget);

    await tapVisible(tester, find.text('Dossiers exclus'));
    expect(find.byType(ExcludedFoldersScreen), findsOneWidget);
    expect(find.text('Aucun dossier exclu'), findsOneWidget);

    await tester.tap(find.text('Exclure un dossier'));
    await tester.pumpAndSettle();
    expect(find.text('Music'), findsOneWidget);
    await tester.tap(find.text('Voice'));
    await tester.pumpAndSettle();

    expect(
      ExcludedFolders.fromStorageValue(
        await fakes.settings.read(SettingKeys.libraryExcludedFolders),
      ).paths,
      {'/storage/emulated/0/WhatsApp/Voice'},
    );
    expect(find.text('Voice'), findsOneWidget);
    expect(find.text('/storage/emulated/0/WhatsApp/Voice'), findsOneWidget);

    // Le dossier déjà exclu n'est plus proposé.
    await tester.tap(find.text('Exclure un dossier'));
    await tester.pumpAndSettle();
    expect(find.text('Voice'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('1 dossier'), findsOneWidget);

    await tapVisible(tester, find.text('Dossiers exclus'));
    await tester.tap(find.byTooltip('Ne plus exclure'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun dossier exclu'), findsOneWidget);
  });

  testWidgets('à propos : version de l’application', (tester) async {
    await openSettings(tester, fakesWith());
    await showInSettings(tester, find.text('Version 1.0.0'));
    expect(find.text('Licences'), findsNothing);
  });

  testWidgets('enregistrement en échec : message', (tester) async {
    await openSettings(
      tester,
      fakesWith(
        settings: FakeSettingsRepository()
          ..writeError = const DatabaseFailure('disque plein'),
      ),
    );
    await tapVisible(tester, find.text('10 s'));
    expect(find.text('Réglage non enregistré.'), findsOneWidget);

    await tapVisible(tester, find.text('Dossiers exclus'));
    await tester.tap(find.text('Exclure un dossier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Music'));
    await tester.pumpAndSettle();
    expect(find.text('Réglage non enregistré.'), findsOneWidget);
  });

  testWidgets('bibliothèque vide : la durée minimale choisie est indiquée', (
    tester,
  ) async {
    final settings = FakeSettingsRepository({
      SettingKeys.libraryMinDurationSeconds: '0',
    });
    await pumpMelodixApp(tester, AppFakes(settings: settings));
    expect(find.textContaining('tirez vers le bas'), findsOneWidget);
    expect(find.textContaining('secondes sont ignorés'), findsNothing);
  });

  for (final (width, height) in [(360.0, 640.0), (915.0, 412.0)]) {
    testWidgets('écran $width × $height : aucun débordement', (tester) async {
      await openSettings(tester, fakesWith(), width: width, height: height);
      await showInSettings(tester, find.text('Version 1.0.0'));
      expect(tester.takeException(), isNull);
    });
  }
}
