import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_settings_repository.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    SettingsRepository repository,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        child: const MelodixApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeMode currentThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('affiche le thème système par défaut', (tester) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);

    await pumpApp(tester, repository);

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Apparence'), findsOneWidget);
    expect(currentThemeMode(tester), ThemeMode.system);
  });

  testWidgets('choisir Sombre applique et persiste le thème', (tester) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);
    await pumpApp(tester, repository);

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

    await pumpApp(tester, repository);

    expect(currentThemeMode(tester), ThemeMode.light);
  });

  testWidgets('affiche l’état d’erreur et permet de réessayer', (tester) async {
    final repository = _MockSettingsRepository();
    var attempts = 0;
    when(() => repository.watch(any())).thenAnswer((_) {
      attempts++;
      return attempts == 1
          ? Stream.error(const DatabaseFailure('lecture impossible'))
          : Stream.value('dark');
    });

    await pumpApp(tester, repository);
    expect(find.text('Une erreur est survenue.'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Apparence'), findsOneWidget);
    expect(currentThemeMode(tester), ThemeMode.dark);
  });

  testWidgets('le menu latéral liste la destination Paramètres', (
    tester,
  ) async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);
    await pumpApp(tester, repository);

    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDrawer), findsOneWidget);

    await tester.tap(find.byType(NavigationDrawerDestination));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDrawer), findsNothing);
  });
}

class _MockSettingsRepository extends Mock implements SettingsRepository {}
