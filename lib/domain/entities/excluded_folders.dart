import 'dart:convert';

/// Dossiers exclus de la bibliothèque (notes vocales, enregistrements
/// d'appels…), persistés en JSON versionné. Les fichiers qu'ils contiennent,
/// sous-dossiers compris, ne sont pas indexés ; ils ne sont jamais
/// supprimés de l'appareil.
final class ExcludedFolders {
  const ExcludedFolders([this.paths = const {}]);

  static const ExcludedFolders none = ExcludedFolders();

  static const int version = 1;

  /// Longueur maximale d'un chemin accepté.
  static const int maxPathLength = 1024;

  /// Chemins absolus normalisés, sans `/` final.
  final Set<String> paths;

  bool get isEmpty => paths.isEmpty;

  /// Vrai si [filePath] se trouve dans un dossier exclu.
  bool excludes(String filePath) =>
      paths.any((folder) => filePath.startsWith('$folder/'));

  /// Ajoute [folder] s'il est valide (voir [sanitize]).
  ExcludedFolders add(String folder) => switch (sanitize(folder)) {
    final path? => ExcludedFolders({...paths, path}),
    null => this,
  };

  ExcludedFolders remove(String folder) =>
      ExcludedFolders({...paths}..remove(folder));

  /// Chemin absolu normalisé, ou `null` s'il est invalide : relatif, avec un
  /// segment `.` ou `..` (remontée hors du dossier), un caractère nul, ou
  /// trop long. Seuls des dossiers de la bibliothèque sont proposés, mais une
  /// valeur persistée est revérifiée à la lecture.
  static String? sanitize(String folder) {
    if (!folder.startsWith('/') ||
        folder.length > maxPathLength ||
        folder.contains('\u0000')) {
      return null;
    }
    final segments = folder.split('/').where((part) => part.isNotEmpty);
    if (segments.isEmpty ||
        segments.any((part) => part == '.' || part == '..')) {
      return null;
    }
    return '/${segments.join('/')}';
  }

  String toStorageValue() =>
      jsonEncode({'v': version, 'paths': paths.toList()..sort()});

  /// Lit une valeur persistée ; une valeur absente, d'une autre version ou
  /// invalide donne [none] ; les chemins invalides sont ignorés.
  static ExcludedFolders fromStorageValue(String? value) {
    if (value == null || value.isEmpty) {
      return none;
    }
    try {
      final json = jsonDecode(value);
      if (json is! Map<String, Object?> || json['v'] != version) {
        return none;
      }
      final paths = json['paths'];
      return ExcludedFolders({
        if (paths is List<Object?>)
          for (final path in paths)
            if (path is String) ?sanitize(path),
      });
    } on FormatException {
      return none;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ExcludedFolders && other.toStorageValue() == toStorageValue();

  @override
  int get hashCode => toStorageValue().hashCode;
}
