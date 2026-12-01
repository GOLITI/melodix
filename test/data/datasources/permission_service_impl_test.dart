import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/datasources/system/permission_service_impl.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
  final calls = <MethodCall>[];
  // Codes du canal natif (PermissionStatusValue.statusByValue).
  const granted = 1;
  const permanentlyDenied = 4;
  late int nativeStatus;

  setUp(() {
    calls.clear();
    nativeStatus = granted;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'checkPermissionStatus' => nativeStatus,
            'requestPermissions' => {
              for (final permission in call.arguments as List<Object?>)
                permission! as int: nativeStatus,
            },
            'openAppSettings' => true,
            _ => throw PlatformException(code: 'inconnu'),
          };
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  test('Android 13+ : READ_MEDIA_AUDIO (Permission.audio)', () async {
    final service = PermissionServiceImpl(sdkInt: () async => 34);

    expect(await service.audioStatus(), AudioPermissionStatus.granted);
    expect(calls.single.arguments, Permission.audio.value);
  });

  test('Android 12 et moins : READ_EXTERNAL_STORAGE', () async {
    final service = PermissionServiceImpl(sdkInt: () async => 32);
    nativeStatus = permanentlyDenied;

    expect(
      await service.requestAudio(),
      AudioPermissionStatus.permanentlyDenied,
    );
    expect(calls.single.arguments, [Permission.storage.value]);
  });

  test('ouvre les réglages système', () async {
    final service = PermissionServiceImpl(sdkInt: () async => 34);

    expect(await service.openSettings(), isTrue);
    expect(calls.single.method, 'openAppSettings');
  });

  test('une erreur de plateforme devient une PermissionFailure', () async {
    final service = PermissionServiceImpl(
      sdkInt: () async => throw PlatformException(code: 'indisponible'),
    );

    await expectLater(service.audioStatus(), throwsA(isA<PermissionFailure>()));
  });

  test('correspondance des statuts de la plateforme', () {
    expect(
      mapPermissionStatus(PermissionStatus.granted),
      AudioPermissionStatus.granted,
    );
    expect(
      mapPermissionStatus(PermissionStatus.limited),
      AudioPermissionStatus.granted,
    );
    expect(
      mapPermissionStatus(PermissionStatus.denied),
      AudioPermissionStatus.denied,
    );
    expect(
      mapPermissionStatus(PermissionStatus.provisional),
      AudioPermissionStatus.denied,
    );
    expect(
      mapPermissionStatus(PermissionStatus.permanentlyDenied),
      AudioPermissionStatus.permanentlyDenied,
    );
    expect(
      mapPermissionStatus(PermissionStatus.restricted),
      AudioPermissionStatus.permanentlyDenied,
    );
  });
}
