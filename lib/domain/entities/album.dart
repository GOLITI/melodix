/// Album de la bibliothèque avec ses agrégats.
///
/// [title] et [artistName] valent une chaîne vide quand la balise manquait.
final class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.trackCount,
    required this.totalDuration,
    this.year,
    this.artworkPath,
  });

  final int id;
  final String title;

  /// Artiste de l'album (balise « album artist », sinon artiste du morceau).
  final int artistId;
  final String artistName;
  final int? year;
  final String? artworkPath;
  final int trackCount;
  final Duration totalDuration;

  @override
  bool operator ==(Object other) =>
      other is Album &&
      other.id == id &&
      other.title == title &&
      other.artistId == artistId &&
      other.artistName == artistName &&
      other.year == year &&
      other.artworkPath == artworkPath &&
      other.trackCount == trackCount &&
      other.totalDuration == totalDuration;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artistId,
    artistName,
    year,
    artworkPath,
    trackCount,
    totalDuration,
  );
}
