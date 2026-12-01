/// Chiffres clés de la bibliothèque.
final class LibrarySummary {
  const LibrarySummary({
    required this.trackCount,
    required this.unavailableCount,
  });

  static const LibrarySummary empty = LibrarySummary(
    trackCount: 0,
    unavailableCount: 0,
  );

  final int trackCount;

  /// Morceaux dont le fichier n'a pas été retrouvé au dernier scan.
  final int unavailableCount;

  @override
  bool operator ==(Object other) =>
      other is LibrarySummary &&
      other.trackCount == trackCount &&
      other.unavailableCount == unavailableCount;

  @override
  int get hashCode => Object.hash(trackCount, unavailableCount);
}
