import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/features/audio_effects/ui/equalizer_screen.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_badge.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_sheet.dart';
import 'package:melodix/features/playback/ui/mini_player.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/equalizer_fakes.dart';
import '../../helpers/fake_settings_repository.dart';
import '../../helpers/library_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Get Lucky', path: '/m/1.mp3'),
    buildTrack(id: 2, title: 'Touch', path: '/m/2.mp3'),
  ];

  AppFakes fakesWith({
    FakeEqualizerPort? equalizer,
    FakeSettingsRepository? settings,
  }) => AppFakes(
    library: FakeLibraryRepository(tracks: tracks),
    equalizer: equalizer,
    settings: settings,
  );

  /// Ouvre l'égaliseur depuis les paramètres, sans rien lire.
  Future<void> openFromSettings(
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
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Égaliseur'));
    await tester.pumpAndSettle();
  }

  /// Lance un morceau puis ouvre le lecteur plein écran.
  Future<void> openNowPlaying(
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
    await tester.tap(find.text('Get Lucky'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MiniPlayer));
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  /// Pastille du minuteur dans le lecteur, avec [text].
  Finder badge(String text) => find.descendant(
    of: find.byType(SleepTimerBadge),
    matching: find.text(text),
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Ferme la feuille du minuteur.
  Future<void> closeSheet(WidgetTester tester) async {
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
  }

  Future<EqualizerSettings> stored(AppFakes fakes) async =>
      EqualizerSettings.fromStorageValue(
        await fakes.settings.read(SettingKeys.equalizer),
      );

  group('égaliseur', () {
    testWidgets('depuis les paramètres, réglable sans aucune lecture', (
      tester,
    ) async {
      final equalizer = FakeEqualizerPort();
      final fakes = fakesWith(equalizer: equalizer);
      await openFromSettings(tester, fakes);

      expect(find.byType(EqualizerScreen), findsOneWidget);
      // Bandes standard d'Android, affichées avant tout morceau.
      expect(find.byType(Slider), findsNWidgets(5));
      expect(find.text('60 Hz'), findsOneWidget);
      expect(find.text('3,6 kHz'), findsOneWidget);
      // Désactivé : réglages grisés.
      expect(tester.widget<ChoiceChip>(chip('Rock')).onSelected, isNull);

      await tester.tap(find.text('Égaliseur activé'));
      await tester.pumpAndSettle();
      await tapVisible(tester, chip('Rock'));
      expect(find.text('+5 dB'), findsNWidgets(2));
      expect((await stored(fakes)).enabled, isTrue);
      expect((await stored(fakes)).preset, EqualizerPreset.rock);
      expect(equalizer.enabled, isTrue);

      // Bandes réelles connues au premier morceau : l'écran les reprend.
      equalizer.connect(
        const EqualizerSpec(
          frequencies: [100, 1000, 10000],
          minDb: -10,
          maxDb: 10,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsNWidgets(3));
      expect(find.text('1 kHz'), findsOneWidget);
    });

    testWidgets('depuis le lecteur : profil appliqué à l’appareil', (
      tester,
    ) async {
      final fakes = fakesWith();
      await openNowPlaying(tester, fakes);
      await tester.tap(find.byTooltip('Égaliseur'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Égaliseur activé'));
      await tester.pumpAndSettle();
      expect(fakes.equalizer.enabled, isTrue);
      await tapVisible(tester, chip('Rock'));
      expect(fakes.equalizer.gains, [5, 3, -2, 3, 5]);
      expect(tester.widget<ChoiceChip>(chip('Rock')).selected, isTrue);
    });

    testWidgets('curseur : passe en Personnalisé, remise à 0 dB', (
      tester,
    ) async {
      final settings = FakeSettingsRepository({
        SettingKeys.equalizer: const EqualizerSettings(
          enabled: true,
          preset: EqualizerPreset.bassBoost,
        ).toStorageValue(),
      });
      final fakes = fakesWith(settings: settings);
      await openFromSettings(tester, fakes);
      expect(tester.widget<ChoiceChip>(chip('Bass Boost')).selected, isTrue);
      expect(find.text('+8 dB'), findsOneWidget);

      await tester.ensureVisible(find.byType(Slider).at(2));
      await tester.drag(find.byType(Slider).at(2), const Offset(0, -40));
      await tester.pumpAndSettle();
      final custom = await stored(fakes);
      expect(custom.preset, isNull);
      expect(custom.customGains[0], 8);
      expect(custom.customGains[2], greaterThan(1));
      expect(fakes.equalizer.gains, custom.customGains);
      expect(tester.widget<ChoiceChip>(chip('Personnalisé')).selected, isTrue);

      await tapVisible(tester, find.text('Remettre à 0 dB'));
      expect(fakes.equalizer.gains, [0, 0, 0, 0, 0]);
      expect((await stored(fakes)).customGains, [0, 0, 0, 0, 0]);
    });

    testWidgets('plateforme sans égaliseur : message', (tester) async {
      await openFromSettings(
        tester,
        fakesWith(equalizer: FakeEqualizerPort(isSupported: false)),
      );
      expect(
        find.text('L\'égaliseur n\'est pas disponible sur cet appareil.'),
        findsOneWidget,
      );
      expect(find.text('Égaliseur activé'), findsNothing);
    });

    testWidgets('échec de l’appareil : message', (tester) async {
      final equalizer = FakeEqualizerPort(spec: FakeEqualizerPort.fiveBands)
        ..error = const AudioEffectFailure('refusé');
      await openFromSettings(tester, fakesWith(equalizer: equalizer));

      await tester.tap(find.text('Égaliseur activé'));
      await tester.pumpAndSettle();
      expect(
        find.text('Réglage de l\'égaliseur non appliqué.'),
        findsOneWidget,
      );
    });
  });

  group('minuteur de sommeil', () {
    testWidgets('depuis le lecteur : décompte, pastille, annulation', (
      tester,
    ) async {
      final fakes = fakesWith();
      await openNowPlaying(tester, fakes);
      await tester.tap(find.byTooltip('Minuteur de sommeil'));
      await tester.pumpAndSettle();
      expect(find.byType(SleepTimerPanel), findsOneWidget);

      await tapVisible(tester, chip('15 min'));
      expect(find.text('Arrêt de la lecture dans 15:00'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(chip('15 min')).selected, isTrue);

      fakes.now = fakes.now.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Arrêt de la lecture dans 10:00'), findsOneWidget);

      await closeSheet(tester);
      expect(badge('10:00'), findsOneWidget);

      await tester.tap(badge('10:00'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Annuler le minuteur'));
      expect(fakes.audioHandler.sleepTimer, const SleepTimerOff());
      expect(find.textContaining('Choisissez quand arrêter'), findsOneWidget);
    });

    testWidgets('depuis les options d’un morceau : personnalisé, fin', (
      tester,
    ) async {
      final fakes = fakesWith();
      await pumpMelodixApp(tester, fakes);
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Get Lucky'),
          matching: find.byTooltip('Plus d\'actions'),
        ),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Minuteur de sommeil'));
      expect(find.byType(SleepTimerPanel), findsOneWidget);

      await tapVisible(tester, chip('Personnalisé'));
      expect(find.text('Durée du minuteur'), findsOneWidget);
      await tester.tap(find.text('Démarrer'));
      await tester.pumpAndSettle();
      expect(find.text('Arrêt de la lecture dans 20:00'), findsOneWidget);
      expect(tester.widget<ChoiceChip>(chip('Personnalisé')).selected, isTrue);

      // Choix abandonné : le minuteur en cours est conservé.
      await tapVisible(tester, chip('Personnalisé'));
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('Arrêt de la lecture dans 20:00'), findsOneWidget);

      await tapVisible(tester, chip('Fin du morceau'));
      expect(
        find.text('Arrêt de la lecture à la fin du morceau'),
        findsOneWidget,
      );
      expect(fakes.audioHandler.sleepTimer, const SleepTimerEndOfTrack());

      await fakes.audioHandler.cancelSleepTimer();
      await tester.pumpAndSettle();
      expect(find.textContaining('Choisissez quand arrêter'), findsOneWidget);
    });
  });

  for (final (width, height) in [(360.0, 640.0), (915.0, 412.0)]) {
    testWidgets('écran $width × $height : aucun débordement', (tester) async {
      final fakes = fakesWith();
      await openNowPlaying(tester, fakes, width: width, height: height);
      await tester.tap(find.byTooltip('Minuteur de sommeil'));
      await tester.pumpAndSettle();
      await tapVisible(tester, chip('30 min'));
      expect(tester.takeException(), isNull);
      await fakes.audioHandler.cancelSleepTimer();
      await closeSheet(tester);

      await tester.tap(find.byTooltip('Égaliseur'));
      await tester.pumpAndSettle();
      expect(find.byType(EqualizerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
