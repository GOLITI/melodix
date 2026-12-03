import 'dart:io';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/services/file_share_port.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'file_share_impl.g.dart';

/// [FileSharePort] adossé à `share_plus` (feuille de partage du système).
final class FileShareImpl implements FileSharePort {
  const FileShareImpl();

  static const String _error = 'Partage impossible';

  @override
  Future<void> shareFile(String filePath, {required String title}) =>
      guardFailure(_error, toFailure: StorageFailure.new, () async {
        if (!File(filePath).existsSync()) {
          throw const StorageFailure('Fichier introuvable');
        }
        await SharePlus.instance.share(
          ShareParams(files: [XFile(filePath)], title: title),
        );
      });
}

@Riverpod(keepAlive: true)
FileSharePort fileShare(Ref ref) => const FileShareImpl();
