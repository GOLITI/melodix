import 'package:melodix/domain/entities/equalizer.dart';

/// Égaliseur matériel de l'appareil.
///
/// Lève uniquement des `Failure`.
abstract interface class EqualizerPort {
  /// Faux si la plateforme n'offre pas d'égaliseur (iOS).
  bool get isSupported;

  /// Bandes de l'appareil, ou `null` tant qu'elles sont inconnues : le
  /// système ne les fournit qu'une fois un premier morceau chargé.
  EqualizerSpec? get spec;

  /// Se termine quand les bandes sont connues.
  Future<EqualizerSpec> get ready;

  Future<void> setEnabled({required bool enabled});

  /// Applique un gain (dB) par bande, dans l'ordre de [spec]. Sans effet
  /// tant que les bandes sont inconnues.
  Future<void> setGains(List<double> gains);
}
