/// Thème choisi par l'utilisateur.
enum ThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const ThemePreference(this.storageValue);

  /// Valeur persistée dans les paramètres.
  final String storageValue;

  /// Retrouve la préférence persistée. Une valeur absente ou inconnue
  /// retombe sur [ThemePreference.system].
  static ThemePreference fromStorageValue(String? value) {
    for (final preference in values) {
      if (preference.storageValue == value) {
        return preference;
      }
    }
    return system;
  }
}
