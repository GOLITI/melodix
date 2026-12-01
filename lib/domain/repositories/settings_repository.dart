/// Stockage clé-valeur des paramètres.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class SettingsRepository {
  /// Valeur associée à [key], ou `null` si elle n'existe pas.
  Future<String?> read(String key);

  /// Flux de la valeur associée à [key]. Émet la valeur courante puis chaque
  /// changement.
  Stream<String?> watch(String key);

  /// Crée ou remplace la valeur associée à [key].
  Future<void> write(String key, String value);
}
