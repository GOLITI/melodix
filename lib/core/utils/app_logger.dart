import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Logger de l'application.
///
/// Désactivé en release (`kReleaseMode`). Ne jamais y passer de chemin absolu
/// ni de donnée utilisateur.
final Logger appLogger = Logger(
  level: kReleaseMode ? Level.off : Level.debug,
  printer: PrettyPrinter(methodCount: 0),
);
