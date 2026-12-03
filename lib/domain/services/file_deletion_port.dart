/// Suppression définitive de fichiers audio du téléphone. Le système peut
/// demander sa propre confirmation (Android 11 et plus).
///
/// Les implémentations lèvent uniquement des `Failure` (`StorageFailure`).
abstract interface class FileDeletionPort {
  /// Supprime [filePaths] ; retourne faux si l'utilisateur refuse.
  Future<bool> deleteFiles(List<String> filePaths);
}
