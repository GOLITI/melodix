import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/domain/entities/equalizer.dart';
import 'package:melodix/features/audio_effects/controllers/equalizer_controller.dart';

/// Carte Égaliseur : interrupteur, profils sonores, un curseur vertical par
/// bande de l'appareil et remise à 0 dB.
class EqualizerCard extends ConsumerWidget {
  const EqualizerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card.filled(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: AsyncValueView(
        value: ref.watch(equalizerControllerProvider),
        onRetry: () => ref.invalidate(equalizerControllerProvider),
        data: (state) => _EqualizerContent(state: state),
      ),
    ),
  );
}

class _EqualizerContent extends ConsumerWidget {
  const _EqualizerContent({required this.state});

  final EqualizerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(equalizerControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    /// Exécute une commande ; un échec est signalé sans bloquer l'écran.
    void run(Future<void> Function() command) => unawaited(
      command().catchError(
        (Object _) => messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.equalizerError))),
        test: (error) => error is Failure,
      ),
    );

    final hint = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (!state.supported) {
      return Row(
        children: [
          Icon(Icons.graphic_eq, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(child: Text(l10n.equalizerUnsupported, style: hint)),
        ],
      );
    }
    final enabled = state.settings.enabled;
    final spec = state.spec;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(Icons.graphic_eq, color: theme.colorScheme.secondary),
          title: Text(l10n.equalizerEnabled),
          value: enabled,
          onChanged: (value) =>
              run(() => controller.setEnabled(enabled: value)),
        ),
        const SizedBox(height: 8),
        Text(l10n.equalizerPresets, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        _PresetChips(
          selected: state.settings.preset,
          onSelected: enabled
              ? (preset) => run(() => controller.selectPreset(preset))
              : null,
        ),
        const SizedBox(height: 16),
        _Bands(
          spec: spec,
          gains: state.gains,
          onChanged: enabled
              ? (band, gain) => run(() => controller.setGain(band, gain))
              : null,
          onChangeEnd: () => run(controller.commit),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: enabled ? () => run(controller.reset) : null,
            icon: const Icon(Icons.restart_alt),
            label: Text(l10n.equalizerReset),
          ),
        ),
      ],
    );
  }
}

/// Puces « Personnalisé » puis profils prédéfinis (rangée défilante).
class _PresetChips extends StatelessWidget {
  const _PresetChips({required this.selected, required this.onSelected});

  /// `null` : réglages personnalisés.
  final EqualizerPreset? selected;
  final void Function(EqualizerPreset? preset)? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = <EqualizerPreset?, String>{
      null: l10n.equalizerPresetCustom,
      EqualizerPreset.bassBoost: l10n.equalizerPresetBassBoost,
      EqualizerPreset.electro: l10n.equalizerPresetElectro,
      EqualizerPreset.rock: l10n.equalizerPresetRock,
      EqualizerPreset.acoustic: l10n.equalizerPresetAcoustic,
      EqualizerPreset.vocal: l10n.equalizerPresetVocal,
      EqualizerPreset.classical: l10n.equalizerPresetClassical,
    };
    final select = onSelected;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final MapEntry(key: preset, value: label) in labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == preset,
                onSelected: select == null ? null : (_) => select(preset),
              ),
            ),
        ],
      ),
    );
  }
}

/// Un curseur vertical par bande : gain au-dessus, fréquence en dessous.
class _Bands extends StatelessWidget {
  const _Bands({
    required this.spec,
    required this.gains,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final EqualizerSpec spec;
  final List<double> gains;
  final void Function(int band, double gain)? onChanged;
  final VoidCallback onChangeEnd;

  static String gainLabel(double gain) {
    final rounded = gain.round();
    return '${rounded > 0 ? '+' : ''}$rounded dB';
  }

  static String frequencyLabel(double frequency, String locale) =>
      frequency < 1000
      ? '${frequency.round()} Hz'
      : '${NumberFormat('0.#', locale).format(frequency / 1000)} kHz';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final change = onChanged;
    final divisions = (spec.maxDb - spec.minDb).round();
    return Row(
      children: [
        for (var band = 0; band < spec.bandCount; band++)
          Expanded(
            child: Column(
              children: [
                Text(
                  gainLabel(gains[band]),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Slider(
                      value: gains[band],
                      min: spec.minDb,
                      max: spec.maxDb,
                      divisions: divisions > 0 ? divisions : null,
                      activeColor: theme.colorScheme.secondary,
                      semanticFormatterCallback: (gain) =>
                          '${frequencyLabel(spec.frequencies[band], locale)} : '
                          '${gainLabel(gain)}',
                      onChanged: change == null
                          ? null
                          : (gain) => change(band, gain),
                      onChangeEnd: (_) => onChangeEnd(),
                    ),
                  ),
                ),
                Text(
                  frequencyLabel(spec.frequencies[band], locale),
                  style: theme.textTheme.labelSmall,
                  maxLines: 1,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
