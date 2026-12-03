/// Erreur métier exposée aux couches supérieures.
///
/// Toute exception technique est convertie en [Failure] avant de quitter la
/// couche data, puis transportée jusqu'à l'interface par `AsyncValue`.
/// [message] est un texte technique fixe, destiné aux logs : il ne contient
/// jamais de donnée utilisateur ni de chemin de fichier.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Échec d'une opération sur la base de données locale.
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Échec d'un accès au stockage de l'appareil (parcours des dossiers,
/// cache des pochettes).
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Échec de lecture d'un fichier audio (absent, illisible, format non pris
/// en charge).
final class PlaybackFailure extends Failure {
  const PlaybackFailure(super.message);
}

/// Échec d'un effet audio de l'appareil (égaliseur).
final class AudioEffectFailure extends Failure {
  const AudioEffectFailure(super.message);
}

/// Erreur imprévue (bug), convertie pour ne jamais bloquer l'interface.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}

/// Échec d'un appel au système de permissions de la plateforme.
final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// Donnée saisie invalide (par exemple un nom de playlist vide).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
