import 'package:device_info_plus/device_info_plus.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/domain/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permission_service_impl.g.dart';

/// [PermissionService] Android fondé sur `permission_handler`.
///
/// Moindre privilège : `READ_MEDIA_AUDIO` (Android 13+, API 33) et
/// `READ_EXTERNAL_STORAGE` uniquement en dessous (déclarée avec
/// `maxSdkVersion="32"` dans le manifeste).
final class PermissionServiceImpl implements PermissionService {
  const PermissionServiceImpl({required this._sdkInt});

  /// Première version d'Android dotée de `READ_MEDIA_AUDIO`.
  static const int readMediaAudioSdk = 33;

  final Future<int> Function() _sdkInt;

  Future<Permission> _permission() async => await _sdkInt() >= readMediaAudioSdk
      ? Permission.audio
      : Permission.storage;

  @override
  Future<AudioPermissionStatus> audioStatus() => _guard(
    'Lecture de l’autorisation audio impossible',
    () async => mapPermissionStatus(await (await _permission()).status),
  );

  @override
  Future<AudioPermissionStatus> requestAudio() => _guard(
    'Demande de l’autorisation audio impossible',
    () async => mapPermissionStatus(await (await _permission()).request()),
  );

  /// Première version d'Android dotée de `POST_NOTIFICATIONS`.
  static const int postNotificationsSdk = 33;

  @override
  Future<void> requestNotifications() => _guard(
    'Demande de l’autorisation des notifications impossible',
    () async {
      if (await _sdkInt() >= postNotificationsSdk) {
        await Permission.notification.request();
      }
    },
  );

  @override
  Future<bool> openSettings() =>
      _guard('Ouverture des réglages impossible', openAppSettings);

  Future<T> _guard<T>(String message, Future<T> Function() action) =>
      guardFailure(message, action, toFailure: PermissionFailure.new);
}

/// Sur Android, seule une demande révèle un refus définitif : une simple
/// vérification renvoie alors [PermissionStatus.denied].
AudioPermissionStatus mapPermissionStatus(PermissionStatus status) =>
    switch (status) {
      PermissionStatus.granted ||
      PermissionStatus.limited => AudioPermissionStatus.granted,
      PermissionStatus.permanentlyDenied ||
      PermissionStatus.restricted => AudioPermissionStatus.permanentlyDenied,
      PermissionStatus.denied ||
      PermissionStatus.provisional => AudioPermissionStatus.denied,
    };

Future<int> _androidSdkInt() async =>
    (await DeviceInfoPlugin().androidInfo).version.sdkInt;

@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) =>
    const PermissionServiceImpl(sdkInt: _androidSdkInt);
