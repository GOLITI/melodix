import 'dart:convert';

/// Tranche de durée d'un morceau.
enum DurationRange {
  any,

  /// Moins de 3 minutes.
  short,

  /// De 3 à 6 minutes.
  medium,

  /// Plus de 6 minutes.
  long;

  static const Duration shortLimit = Duration(minutes: 3);
  static const Duration longLimit = Duration(minutes: 6);
}

/// Filtres combinables des morceaux (onglet Morceaux et recherche), tous
/// appliqués ensemble. Persistés en JSON versionné.
final class TrackFilter {
  const TrackFilter({
    this.genres = const {},
    this.duration = DurationRange.any,
    this.folders = const {},
    this.favoritesOnly = false,
  });

  /// Aucun filtre.
  static const TrackFilter none = TrackFilter();

  /// Version du format JSON.
  static const int version = 1;

  final Set<String> genres;
  final DurationRange duration;

  /// Dossiers (chemins complets) ; un morceau d'un sous-dossier est inclus.
  final Set<String> folders;
  final bool favoritesOnly;

  /// Nombre de critères actifs (pastille du bouton Filtres).
  int get activeCount => [
    genres.isNotEmpty,
    duration != DurationRange.any,
    folders.isNotEmpty,
    favoritesOnly,
  ].where((active) => active).length;

  bool get isEmpty => activeCount == 0;

  TrackFilter copyWith({
    Set<String>? genres,
    DurationRange? duration,
    Set<String>? folders,
    bool? favoritesOnly,
  }) => TrackFilter(
    genres: genres ?? this.genres,
    duration: duration ?? this.duration,
    folders: folders ?? this.folders,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
  );

  String toStorageValue() => jsonEncode({
    'v': version,
    'genres': (genres.toList()..sort()),
    'duration': duration.name,
    'folders': (folders.toList()..sort()),
    'favoritesOnly': favoritesOnly,
  });

  /// Lit une valeur persistée ; une valeur absente, d'une autre version ou
  /// invalide donne [none].
  static TrackFilter fromStorageValue(String? value) {
    if (value == null || value.isEmpty) {
      return none;
    }
    try {
      final json = jsonDecode(value);
      if (json is! Map<String, Object?> || json['v'] != version) {
        return none;
      }
      return TrackFilter(
        genres: _strings(json['genres']),
        duration: DurationRange.values.firstWhere(
          (range) => range.name == json['duration'],
          orElse: () => DurationRange.any,
        ),
        folders: _strings(json['folders']),
        favoritesOnly: json['favoritesOnly'] == true,
      );
    } on FormatException {
      return none;
    }
  }

  static Set<String> _strings(Object? value) => value is List<Object?>
      ? {for (final item in value) ?(item is String ? item : null)}
      : const {};

  @override
  bool operator ==(Object other) =>
      other is TrackFilter && other.toStorageValue() == toStorageValue();

  @override
  int get hashCode => toStorageValue().hashCode;
}

/// Valeurs proposées par la feuille de filtres, tirées de la bibliothèque.
final class FilterOptions {
  const FilterOptions({this.genres = const [], this.folders = const []});

  static const FilterOptions empty = FilterOptions();

  /// Genres, par ordre alphabétique.
  final List<String> genres;

  /// Dossiers contenant des morceaux, par ordre alphabétique.
  final List<String> folders;

  @override
  bool operator ==(Object other) =>
      other is FilterOptions &&
      _sameList(other.genres, genres) &&
      _sameList(other.folders, folders);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(genres), Object.hashAll(folders));

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }
    return true;
  }
}
