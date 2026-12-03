import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_info.g.dart';

/// Version de l'application affichée dans « À propos » : `1.0.0`.
@Riverpod(keepAlive: true)
Future<String> appVersion(Ref ref) => guardFailure(
  'Version de l’application illisible',
  () async => (await PackageInfo.fromPlatform()).version,
  toFailure: UnexpectedFailure.new,
);
