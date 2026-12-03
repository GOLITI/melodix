import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/file_deletion_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = FileDeletionImpl.defaultChannel;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answer(Object? Function() reply) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return reply();
      });

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('chemins transmis au système ; acceptation ou refus', () async {
    answer(() => true);
    expect(await const FileDeletionImpl().deleteFiles(['/m/a.mp3']), isTrue);
    expect(calls.single.method, 'deleteFiles');
    expect(calls.single.arguments, {
      'paths': ['/m/a.mp3'],
    });

    answer(() => false);
    expect(await const FileDeletionImpl().deleteFiles(['/m/a.mp3']), isFalse);
  });

  test('erreur du système : StorageFailure', () async {
    answer(() => throw PlatformException(code: 'not_found'));
    await expectLater(
      const FileDeletionImpl().deleteFiles(['/m/a.mp3']),
      throwsA(isA<StorageFailure>()),
    );
  });
}
