import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/services/equalizer_port.dart';

/// Égaliseur simulé : bandes fournies par [connect] (premier morceau
/// chargé), réglages appliqués enregistrés.
final class FakeEqualizerPort implements EqualizerPort {
  FakeEqualizerPort({this.isSupported = true, EqualizerSpec? spec}) {
    if (spec != null) {
      connect(spec);
    }
  }

  static const EqualizerSpec fiveBands = EqualizerSpec.standard;

  @override
  final bool isSupported;

  final Completer<EqualizerSpec> _ready = Completer();
  EqualizerSpec? _spec;

  bool? enabled;
  List<double>? gains;

  /// Erreur levée par les réglages.
  Failure? error;

  /// Simule le premier chargement d'un morceau : bandes connues.
  void connect(EqualizerSpec spec) {
    _spec = spec;
    _ready.complete(spec);
  }

  @override
  EqualizerSpec? get spec => _spec;

  @override
  Future<EqualizerSpec> get ready => _ready.future;

  @override
  Future<void> setEnabled({required bool enabled}) async {
    if (error case final failure?) {
      throw failure;
    }
    this.enabled = enabled;
  }

  @override
  Future<void> setGains(List<double> gains) async {
    if (error case final failure?) {
      throw failure;
    }
    this.gains = gains;
  }
}
