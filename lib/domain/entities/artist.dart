/// Artiste de la bibliothèque avec ses agrégats.
///
/// [name] vaut une chaîne vide pour les morceaux sans balise d'artiste.
final class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.albumCount,
    required this.trackCount,
    this.artworkPath,
  });

  final int id;
  final String name;

  /// Nombre d'albums contenant au moins un morceau de l'artiste.
  final int albumCount;
  final int trackCount;

  /// Pochette d'un de ses albums, utilisée comme avatar.
  final String? artworkPath;

  @override
  bool operator ==(Object other) =>
      other is Artist &&
      other.id == id &&
      other.name == name &&
      other.albumCount == albumCount &&
      other.trackCount == trackCount &&
      other.artworkPath == artworkPath;

  @override
  int get hashCode =>
      Object.hash(id, name, albumCount, trackCount, artworkPath);
}
