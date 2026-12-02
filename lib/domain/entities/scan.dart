/// Type de scan de la bibliothèque.
enum ScanMode {
  /// Ne relit que les fichiers nouveaux ou modifiés et marque indisponibles
  /// les fichiers disparus.
  incremental,

  /// Relit tous les fichiers et supprime de la base ceux déjà marqués
  /// indisponibles et toujours absents.
  full,
}

/// Étape d'un scan en cours.
enum ScanPhase { listing, reading, finishing }

/// Événement émis pendant un scan.
sealed class ScanProgress {
  const ScanProgress();
}

final class ScanRunning extends ScanProgress {
  const ScanRunning(this.phase, {this.processed = 0, this.total = 0});

  final ScanPhase phase;

  /// Fichiers lus pendant l'étape [ScanPhase.reading].
  final int processed;
  final int total;

  @override
  bool operator ==(Object other) =>
      other is ScanRunning &&
      other.phase == phase &&
      other.processed == processed &&
      other.total == total;

  @override
  int get hashCode => Object.hash(phase, processed, total);
}

final class ScanCompleted extends ScanProgress {
  const ScanCompleted(this.report);

  final ScanReport report;
}

/// Bilan d'un scan terminé.
final class ScanReport {
  const ScanReport({
    required this.mode,
    required this.added,
    required this.updated,
    required this.markedUnavailable,
    required this.removed,
    required this.skippedTooShort,
    required this.skippedDuplicates,
    required this.failed,
    required this.elapsed,
  });

  final ScanMode mode;
  final int added;
  final int updated;
  final int markedUnavailable;
  final int removed;
  final int skippedTooShort;

  /// Doublons logiques ignorés (même titre, artiste et durée qu'un morceau
  /// déjà indexé). Les fichiers restent sur l'appareil.
  final int skippedDuplicates;

  /// Fichiers illisibles ou au format non reconnu.
  final int failed;
  final Duration elapsed;
}
