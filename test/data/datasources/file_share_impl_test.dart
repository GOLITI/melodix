import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/file_share_impl.dart';

void main() {
  test('fichier disparu : StorageFailure, rien n’est partagé', () async {
    await expectLater(
      const FileShareImpl().shareFile('/introuvable/a.mp3', title: 'A'),
      throwsA(isA<StorageFailure>()),
    );
  });
}
