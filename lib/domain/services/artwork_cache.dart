/// Cache disque borné des pochettes.
///
/// Lève uniquement des `Failure`.
abstract interface class ArtworkCache {
  /// Supprime les pochettes qui ne sont plus référencées, puis les plus
  /// anciennes tant que la taille maximale est dépassée.
  ///
  /// Retourne les pochettes référencées qui ont été évincées.
  Future<Set<String>> prune(Set<String> referenced);
}
