/// Fichier audio trouvé sur l'appareil, identifié par son chemin.
///
/// La taille et la date de modification servent à détecter, lors d'un scan
/// incrémental, les fichiers modifiés depuis leur indexation.
final class AudioFileStamp {
  const AudioFileStamp({
    required this.path,
    required this.size,
    required this.modified,
  });

  final String path;
  final int size;
  final DateTime modified;

  /// Vrai si [other] décrit le même contenu. La date est comparée à la
  /// seconde, précision avec laquelle elle est stockée en base.
  bool hasSameContentAs(AudioFileStamp other) =>
      size == other.size &&
      modified.millisecondsSinceEpoch ~/ 1000 ==
          other.modified.millisecondsSinceEpoch ~/ 1000;

  @override
  bool operator ==(Object other) =>
      other is AudioFileStamp &&
      other.path == path &&
      other.size == size &&
      other.modified == modified;

  @override
  int get hashCode => Object.hash(path, size, modified);
}

/// Fichier déjà présent dans la bibliothèque.
final class IndexedFile {
  const IndexedFile({required this.stamp, required this.isAvailable});

  final AudioFileStamp stamp;
  final bool isAvailable;
}
