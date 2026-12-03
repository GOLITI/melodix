import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/services/equalizer_port.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'equalizer_port_impl.g.dart';

/// Égaliseur unique de l'application : celui d'Android, branché sur le
/// lecteur ; ailleurs (iOS), aucun égaliseur n'est disponible.
@Riverpod(keepAlive: true)
EqualizerPort equalizerPort(Ref ref) => Platform.isAndroid
    ? AndroidEqualizerPort(AndroidEqualizer())
    : const UnsupportedEqualizerPort();

/// [EqualizerPort] fondé sur l'`AndroidEqualizer` de `just_audio`. Les gains
/// sont conservés par `just_audio` et réappliqués à chaque réactivation du
/// lecteur.
final class AndroidEqualizerPort implements EqualizerPort {
  AndroidEqualizerPort(this.effect) {
    unawaited(effect.parameters.then((parameters) => _parameters = parameters));
  }

  /// Effet à brancher sur le lecteur (`JustAudioPlayer`).
  final AndroidEqualizer effect;
  AndroidEqualizerParameters? _parameters;

  @override
  bool get isSupported => true;

  @override
  EqualizerSpec? get spec => switch (_parameters) {
    final parameters? => _toSpec(parameters),
    null => null,
  };

  @override
  Future<EqualizerSpec> get ready => effect.parameters.then(_toSpec);

  static EqualizerSpec _toSpec(AndroidEqualizerParameters parameters) =>
      EqualizerSpec(
        frequencies: [
          for (final band in parameters.bands) band.centerFrequency,
        ],
        minDb: parameters.minDecibels,
        maxDb: parameters.maxDecibels,
      );

  @override
  Future<void> setEnabled({required bool enabled}) => guardFailure(
    'Égaliseur non activé',
    () => effect.setEnabled(enabled),
    toFailure: AudioEffectFailure.new,
  );

  @override
  Future<void> setGains(List<double> gains) =>
      guardFailure('Gains de l’égaliseur non appliqués', () async {
        final bands = _parameters?.bands ?? const [];
        for (
          var index = 0;
          index < bands.length && index < gains.length;
          index++
        ) {
          await bands[index].setGain(gains[index]);
        }
      }, toFailure: AudioEffectFailure.new);
}

/// Plateforme sans égaliseur.
final class UnsupportedEqualizerPort implements EqualizerPort {
  const UnsupportedEqualizerPort();

  @override
  bool get isSupported => false;

  @override
  EqualizerSpec? get spec => null;

  @override
  Future<EqualizerSpec> get ready =>
      Future.error(const AudioEffectFailure('Égaliseur indisponible'));

  @override
  Future<void> setEnabled({required bool enabled}) async {}

  @override
  Future<void> setGains(List<double> gains) async {}
}
