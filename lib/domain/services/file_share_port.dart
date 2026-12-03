/// Partage de fichiers audio vers une autre application (feuille de partage
/// du système).
///
/// Les implémentations lèvent uniquement des `Failure` (`StorageFailure` si
/// le fichier n'existe plus).
abstract interface class FileSharePort {
  Future<void> shareFile(String filePath, {required String title});
}
