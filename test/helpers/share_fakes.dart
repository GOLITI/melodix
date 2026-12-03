import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/services/file_deletion_port.dart';
import 'package:melodix/domain/services/file_share_port.dart';

/// Suppression simulée : [accept] répond à la confirmation du système.
final class FakeFileDeletion implements FileDeletionPort {
  final List<String> deleted = [];
  bool accept = true;

  /// Erreur levée par la prochaine suppression.
  Failure? error;

  @override
  Future<bool> deleteFiles(List<String> filePaths) async {
    if (error case final failure?) {
      throw failure;
    }
    if (accept) {
      deleted.addAll(filePaths);
    }
    return accept;
  }
}

/// Partage simulé : mémorise les fichiers partagés.
final class FakeFileShare implements FileSharePort {
  final List<String> shared = [];

  /// Erreur levée par le prochain partage.
  Failure? error;

  @override
  Future<void> shareFile(String filePath, {required String title}) async {
    if (error case final failure?) {
      throw failure;
    }
    shared.add(filePath);
  }
}
