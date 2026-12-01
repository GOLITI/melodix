import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_settings_repository.dart';

void main() {
  ProviderContainer createContainer(SettingsRepository repository) {
    final container = ProviderContainer.test(
      retry: noAutomaticRetry,
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    return container;
  }

  /// Écoute le contrôleur (un provider non écouté est mis en pause) et
  /// attend sa première valeur.
  Future<ThemePreference> listenFirstValue(ProviderContainer container) =>
      container.listen(themeControllerProvider.future, (_, _) {}).read();

  test('expose la préférence persistée', () async {
    final repository = FakeSettingsRepository({'theme_preference': 'dark'});
    addTearDown(repository.dispose);
    final container = createContainer(repository);

    expect(await listenFirstValue(container), ThemePreference.dark);
  });

  test('select persiste et diffuse la nouvelle préférence', () async {
    final repository = FakeSettingsRepository();
    addTearDown(repository.dispose);
    final container = createContainer(repository);
    await listenFirstValue(container);

    await container
        .read(themeControllerProvider.notifier)
        .select(ThemePreference.light);
    await pumpEventQueue();

    expect(
      container.read(themeControllerProvider).value,
      ThemePreference.light,
    );
    expect(await repository.read('theme_preference'), 'light');
  });

  test('un échec d’écriture est exposé en AsyncError', () async {
    final repository = _MockSettingsRepository();
    when(() => repository.watch(any()))
        .thenAnswer((_) => Stream.value('system'));
    when(() => repository.write(any(), any()))
        .thenThrow(const DatabaseFailure('écriture impossible'));
    final container = createContainer(repository);
    await listenFirstValue(container);

    await container
        .read(themeControllerProvider.notifier)
        .select(ThemePreference.dark);

    expect(
      container.read(themeControllerProvider).error,
      isA<DatabaseFailure>(),
    );
  });
}

class _MockSettingsRepository extends Mock implements SettingsRepository {}
