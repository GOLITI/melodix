import 'dart:async';

import 'package:melodix/data/audio/equalizer_port_impl.dart';
import 'package:melodix/data/repositories/settings_repository_impl.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/domain/usecases/equalizer_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'equalizer_controller.g.dart';

/// État de l'écran Égaliseur.
final class EqualizerState {
  const EqualizerState({
    required this.supported,
    required this.settings,
    this.spec = EqualizerSpec.standard,
  });

  /// Faux si la plateforme n'a pas d'égaliseur (iOS).
  final bool supported;
  final EqualizerSettings settings;

  /// Bandes affichées : celles de l'appareil, ou les bandes standard
  /// d'Android tant qu'aucun morceau n'a été chargé.
  final EqualizerSpec spec;

  /// Gains affichés, un par bande.
  List<double> get gains => settings.gainsFor(spec);

  EqualizerState copyWith({EqualizerSettings? settings, EqualizerSpec? spec}) =>
      EqualizerState(
        supported: supported,
        settings: settings ?? this.settings,
        spec: spec ?? this.spec,
      );
}

@riverpod
EqualizerPreferences equalizerPreferences(Ref ref) => EqualizerPreferences(
  ref.watch(settingsRepositoryProvider),
  ref.watch(equalizerPortProvider),
);

/// ViewModel de l'égaliseur : activation, profils, réglage par bande.
/// Chaque changement est appliqué à l'appareil puis enregistré.
///
/// Les commandes lèvent une `Failure` si l'appareil ou l'enregistrement
/// échoue.
@riverpod
class EqualizerController extends _$EqualizerController {
  @override
  Future<EqualizerState> build() async {
    final port = ref.watch(equalizerPortProvider);
    if (!port.isSupported) {
      return const EqualizerState(
        supported: false,
        settings: EqualizerSettings.initial,
      );
    }
    final settings = await ref.watch(equalizerPreferencesProvider).load();
    final spec = port.spec;
    if (spec == null) {
      // Réglable tout de suite sur les bandes standard ; les bandes réelles
      // remplacent celles-ci au premier morceau chargé.
      unawaited(
        port.ready.then((spec) {
          if (!ref.mounted) {
            return;
          }
          if (state.value case final current?) {
            state = AsyncData(current.copyWith(spec: spec));
          } else {
            ref.invalidateSelf();
          }
        }, onError: (_) {}),
      );
    }
    return EqualizerState(
      supported: true,
      settings: settings,
      spec: spec ?? EqualizerSpec.standard,
    );
  }

  EqualizerPreferences get _preferences =>
      ref.read(equalizerPreferencesProvider);

  Future<void> setEnabled({required bool enabled}) =>
      _update((settings) => settings.withEnabled(enabled: enabled));

  /// Choisit un profil ; `null` revient aux réglages personnalisés.
  Future<void> selectPreset(EqualizerPreset? preset) =>
      _update((settings) => settings.withPreset(preset));

  /// Règle la bande [band] (passe en « Personnalisé »). Appliqué tout de
  /// suite, enregistré par [commit] à la fin du geste.
  Future<void> setGain(int band, double gain) async {
    final gains = [...?state.value?.gains];
    if (band < 0 || band >= gains.length) {
      return;
    }
    gains[band] = gain;
    await _update((settings) => settings.withCustomGains(gains), save: false);
  }

  /// Enregistre les réglages courants.
  Future<void> commit() async {
    if (state.value case final current?) {
      await _preferences.save(current.settings);
    }
  }

  /// Remet toutes les bandes à 0 dB (réglages personnalisés).
  Future<void> reset() => _update(
    (settings) => settings.withCustomGains(
      List.filled(state.value?.spec.bandCount ?? 0, 0),
    ),
  );

  Future<void> _update(
    EqualizerSettings Function(EqualizerSettings settings) change, {
    bool save = true,
  }) async {
    final current = state.value;
    if (current == null || !current.supported) {
      return;
    }
    final settings = change(current.settings);
    state = AsyncData(current.copyWith(settings: settings));
    await _preferences.apply(settings);
    if (save) {
      await _preferences.save(settings);
    }
  }
}
