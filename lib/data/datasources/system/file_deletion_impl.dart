import 'package:flutter/services.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/services/file_deletion_port.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'file_deletion_impl.g.dart';

/// [FileDeletionPort] adossé au pont natif Android (`MainActivity`) : la
/// médiathèque du système supprime les fichiers après sa propre
/// confirmation, sans permission d'accès à tous les fichiers.
final class FileDeletionImpl implements FileDeletionPort {
  const FileDeletionImpl([this._channel = defaultChannel]);

  static const MethodChannel defaultChannel = MethodChannel(
    'com.goliti.melodix/files',
  );

  final MethodChannel _channel;

  static const String _error = 'Suppression impossible';

  @override
  Future<bool> deleteFiles(List<String> filePaths) => guardFailure(
    _error,
    toFailure: StorageFailure.new,
    () async =>
        await _channel.invokeMethod<bool>('deleteFiles', {
          'paths': filePaths,
        }) ??
        false,
  );
}

@Riverpod(keepAlive: true)
FileDeletionPort fileDeletion(Ref ref) => const FileDeletionImpl();
