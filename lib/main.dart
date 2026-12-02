import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/app.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';
import 'package:melodix/core/utils/provider_retry.dart';
import 'package:melodix/data/audio/audio_handler_provider.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_robotoFlexLicense);
  final container = ProviderContainer(retry: noAutomaticRetry);

  // Ouvre la base (migrations comprises) et charge le thème persisté avant
  // le premier rendu, pour éviter un changement de thème visible.
  // Le provider doit être écouté : non écouté, Riverpod le met en pause et
  // son flux n'émet jamais.
  final initialTheme = container.listen(
    themeControllerProvider.future,
    (_, _) {},
  );
  try {
    await initialTheme.read();
  } on Failure catch (failure, stackTrace) {
    // L'erreur reste exposée par le contrôleur : l'écran des paramètres
    // affiche son état d'erreur et propose de réessayer.
    appLogger.e(
      'Initialisation impossible',
      error: failure,
      stackTrace: stackTrace,
    );
  } finally {
    initialTheme.close();
  }

  // Enregistre le lecteur auprès du système (notification, écran
  // verrouillé, Bluetooth) et restaure la session précédente.
  final audioHandler = container.listen(audioHandlerProvider.future, (_, _) {});
  try {
    await audioHandler.read();
  } finally {
    audioHandler.close();
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const MelodixApp()),
  );
}

/// Licence OFL de la police Roboto Flex embarquée.
Stream<LicenseEntry> _robotoFlexLicense() async* {
  yield LicenseEntryWithLineBreaks(const [
    'Roboto Flex',
  ], await rootBundle.loadString('assets/fonts/RobotoFlex-OFL.txt'));
}
