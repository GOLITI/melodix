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
