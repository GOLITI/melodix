import 'package:melodix/domain/entities/setting_keys.dart';
import 'package:melodix/domain/repositories/settings_repository.dart';

/// Observe la date du dernier scan réussi (`null` si aucun).
final class WatchLastScan {
  const WatchLastScan(this._settings);

  final SettingsRepository _settings;

  Stream<DateTime?> call() =>
      _settings.watch(SettingKeys.libraryLastScanAt).map((value) {
        final milliseconds = int.tryParse(value ?? '');
        return milliseconds == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(milliseconds);
      });
}
