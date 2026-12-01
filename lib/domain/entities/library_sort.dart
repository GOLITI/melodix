/// Critères de tri de la liste des morceaux.
enum TrackSortField { title, artist, album, dateAdded, duration }

/// Critères de tri de la liste des albums.
enum AlbumSortField { title, artist, year }

/// Critères de tri de la liste des artistes.
enum ArtistSortField { name, trackCount }

/// Tri d'une liste de la bibliothèque : un critère et un sens.
final class LibrarySort<F extends Enum> {
  const LibrarySort(this.field, {this.ascending = true});

  final F field;
  final bool ascending;

  /// Valeur persistée dans les paramètres, par exemple `title:asc`.
  String get storageValue => '${field.name}:${ascending ? 'asc' : 'desc'}';

  /// Relit un tri persisté. Une valeur absente ou invalide retombe sur
  /// [fallback].
  static LibrarySort<F> fromStorageValue<F extends Enum>(
    String? value, {
    required List<F> fields,
    required LibrarySort<F> fallback,
  }) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2) {
      return fallback;
    }
    final direction = switch (parts[1]) {
      'asc' => true,
      'desc' => false,
      _ => null,
    };
    for (final field in fields) {
      if (field.name == parts[0] && direction != null) {
        return LibrarySort(field, ascending: direction);
      }
    }
    return fallback;
  }

  LibrarySort<F> copyWith({F? field, bool? ascending}) =>
      LibrarySort(field ?? this.field, ascending: ascending ?? this.ascending);

  @override
  bool operator ==(Object other) =>
      other is LibrarySort<F> &&
      other.field == field &&
      other.ascending == ascending;

  @override
  int get hashCode => Object.hash(field, ascending);
}
