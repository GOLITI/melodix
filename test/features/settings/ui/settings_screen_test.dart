import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_settings_repository.dart';

void main() {
  // Police réelle de l'application, chargée une fois avant les tests : la
  // police de test par défaut est bien plus large et fausserait la mesure.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fontBytes = File('assets/fonts/RobotoFlex.ttf').readAsBytesSync();
    await (FontLoader(
      'RobotoFlex',
    )..addFont(Future.value(ByteData.sublistView(fontBytes)))).load();
  });

  Future<void> openSettings(
    WidgetTester tester,
    SettingsRepository repository, {
    double logicalWidth = 412,
  }) async {
    await pumpMelodixApp(
      tester,
      AppFakes(settings: repository),
      logicalWidth: logicalWidth,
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

  ThemeMode currentThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('le tiroir ouvre les paramètres, la flèche y ramène', (
    tester,
  ) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);

    await openSettings(tester, repository);

    expect(find.text('Thème'), findsOneWidget);
    expect(find.text('Apparence'), findsNothing);
    expect(find.byTooltip('Ouvrir le menu'), findsNothing);
    expect(currentThemeMode(tester), ThemeMode.system);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Thème'), findsNothing);
    expect(find.byTooltip('Ouvrir le menu'), findsOneWidget);
  });

  testWidgets('les libellés du thème s’affichent en entier (360 points)', (
    tester,
  ) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);

    await openSettings(tester, repository, logicalWidth: 360);

    for (final label in ['Système', 'Clair', 'Sombre']) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(
          paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
        ),
        reason: '« $label » est tronqué',
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('choisir Sombre applique et persiste le thème', (tester) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);
    await openSettings(tester, repository);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();

    expect(currentThemeMode(tester), ThemeMode.dark);
    expect(await repository.read(SettingKeys.themePreference), 'dark');
  });

  testWidgets('restaure le thème persisté au démarrage', (tester) async {
    final repository = FakeSettingsRepository({
      SettingKeys.themePreference: 'light',
    });
    addTearDown(repository.dispose);

    await pumpMelodixApp(tester, AppFakes(settings: repository));

    expect(currentThemeMode(tester), ThemeMode.light);
  });

  testWidgets('affiche l’état d’erreur et permet de réessayer', (tester) async {
    final repository = _MockSettingsRepository();
    var themeAttempts = 0;
    when(() => repository.watch(any())).thenAnswer((invocation) {
      if (invocation.positionalArguments.single !=
          SettingKeys.themePreference) {
        return Stream.value(null);
      }
      themeAttempts++;
      return themeAttempts == 1
          ? Stream.error(const DatabaseFailure('lecture impossible'))
          : Stream.value('dark');
    });
    when(() => repository.read(any())).thenAnswer((_) async => null);
    when(() => repository.write(any(), any())).thenAnswer((_) async {});

    await openSettings(tester, repository);
    expect(find.text('Une erreur est survenue.'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Thème'), findsOneWidget);
    expect(currentThemeMode(tester), ThemeMode.dark);
  });
}

class _MockSettingsRepository extends Mock implements SettingsRepository {}
