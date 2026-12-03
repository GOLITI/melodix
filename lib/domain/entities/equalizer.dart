import 'dart:convert';
import 'dart:math' as math;

/// Bandes de l'égaliseur de l'appareil : fréquences centrales (Hz) et
/// limites de gain (dB). Leur nombre dépend du téléphone (souvent 5).
final class EqualizerSpec {
  const EqualizerSpec({
    required this.frequencies,
    required this.minDb,
    required this.maxDb,
  });

  /// Bandes de l'égaliseur standard d'Android, affichées tant que celles
  /// de l'appareil sont inconnues (aucun morceau chargé depuis le
  /// lancement).
  static const EqualizerSpec standard = EqualizerSpec(
    frequencies: [60, 230, 910, 3600, 14000],
    minDb: -15,
    maxDb: 15,
  );

  final List<double> frequencies;
  final double minDb;
  final double maxDb;

  int get bandCount => frequencies.length;

  /// Ramène [gain] dans les limites de l'appareil.
  double clamp(double gain) => gain.clamp(minDb, maxDb).toDouble();

  @override
  bool operator ==(Object other) =>
      other is EqualizerSpec &&
      other.minDb == minDb &&
      other.maxDb == maxDb &&
      other.frequencies.join(',') == frequencies.join(',');

  @override
  int get hashCode => Object.hash(minDb, maxDb, Object.hashAll(frequencies));
}

/// Profils sonores prédéfinis.
///
/// Chaque profil est une courbe de gain définie sur [curveFrequencies] ;
/// elle est interpolée (en échelle logarithmique) sur les bandes réelles de
/// l'appareil, quel que soit leur nombre.
enum EqualizerPreset {
  bassBoost([8, 5, 1, 0, 0]),
  electro([6, 3, -1, 3, 5]),
  rock([5, 3, -2, 3, 5]),
  acoustic([3, 2, 1, 2, 3]),
  vocal([-2, 1, 5, 3, 1]),
  classical([4, 2, -1, 2, 4]);

  const EqualizerPreset(this._curve);

  /// Fréquences (Hz) des points de la courbe des profils.
  static const List<double> curveFrequencies = [60, 230, 910, 3600, 14000];

  final List<double> _curve;

  /// Gain (dB) du profil à [frequency] Hz.
  double gainAt(double frequency) {
    final x = _log(frequency);
    if (x <= _log(curveFrequencies.first)) {
      return _curve.first;
    }
    for (var index = 1; index < curveFrequencies.length; index++) {
      final upper = _log(curveFrequencies[index]);
      if (x <= upper) {
        final lower = _log(curveFrequencies[index - 1]);
        final t = (x - lower) / (upper - lower);
        return _curve[index - 1] + (_curve[index] - _curve[index - 1]) * t;
      }
    }
    return _curve.last;
  }

  /// Gains du profil sur les bandes de [spec], arrondis au dB.
  List<double> gainsFor(EqualizerSpec spec) => [
    for (final frequency in spec.frequencies)
      spec.clamp(gainAt(frequency).roundToDouble()),
  ];

  static EqualizerPreset? fromName(Object? name) =>
      values.where((preset) => preset.name == name).firstOrNull;

  static double _log(double frequency) => math.log(math.max(frequency, 1));
}

/// Réglages de l'égaliseur choisis par l'utilisateur, persistés en JSON
/// versionné.
///
/// [preset] nul signifie « Personnalisé » : les gains appliqués sont alors
/// [customGains], conservés quand un profil est choisi puis abandonné.
final class EqualizerSettings {
  const EqualizerSettings({
    this.enabled = false,
    this.preset,
    this.customGains = const [],
  });

  static const EqualizerSettings initial = EqualizerSettings();

  static const int version = 1;

  final bool enabled;
  final EqualizerPreset? preset;
  final List<double> customGains;

  /// Gains (dB) à appliquer sur les bandes de [spec]. Des gains
  /// personnalisés enregistrés pour un autre nombre de bandes sont ignorés
  /// (égaliseur plat).
  List<double> gainsFor(EqualizerSpec spec) {
    if (preset case final preset?) {
      return preset.gainsFor(spec);
    }
    if (customGains.length != spec.bandCount) {
      return List.filled(spec.bandCount, 0);
    }
    return [for (final gain in customGains) spec.clamp(gain)];
  }

  EqualizerSettings withEnabled({required bool enabled}) => EqualizerSettings(
    enabled: enabled,
    preset: preset,
    customGains: customGains,
  );

  /// Choisit [preset] ; `null` revient aux gains personnalisés.
  EqualizerSettings withPreset(EqualizerPreset? preset) => EqualizerSettings(
    enabled: enabled,
    preset: preset,
    customGains: customGains,
  );

  /// Passe en « Personnalisé » avec [gains].
  EqualizerSettings withCustomGains(List<double> gains) => EqualizerSettings(
    enabled: enabled,
    customGains: List.unmodifiable(gains),
  );

  String toStorageValue() => jsonEncode({
    'v': version,
    'enabled': enabled,
    'preset': preset?.name,
    'custom': customGains,
  });

  /// Lit une valeur persistée ; une valeur absente, d'une autre version ou
  /// invalide donne [initial].
  static EqualizerSettings fromStorageValue(String? value) {
    if (value == null || value.isEmpty) {
      return initial;
    }
    try {
      final json = jsonDecode(value);
      if (json is! Map<String, Object?> || json['v'] != version) {
        return initial;
      }
      final custom = json['custom'];
      return EqualizerSettings(
        enabled: json['enabled'] == true,
        preset: EqualizerPreset.fromName(json['preset']),
        customGains: custom is List<Object?>
            ? List.unmodifiable([
                for (final gain in custom)
                  if (gain is num && gain.isFinite) gain.toDouble(),
              ])
            : const [],
      );
    } on FormatException {
      return initial;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is EqualizerSettings && other.toStorageValue() == toStorageValue();

  @override
  int get hashCode => toStorageValue().hashCode;
}
