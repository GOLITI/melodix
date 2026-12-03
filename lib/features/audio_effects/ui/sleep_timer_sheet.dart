import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/features/audio_effects/controllers/sleep_timer_controller.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Ouvre la feuille du minuteur de sommeil (depuis le lecteur ou la
/// feuille d'actions d'un morceau).
Future<void> showSleepTimerSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: SleepTimerPanel(),
        ),
      ),
    );

/// Minuteur de sommeil : durées prédéfinies, fin du morceau, durée
/// personnalisée, compte à rebours et annulation.
class SleepTimerPanel extends ConsumerWidget {
  const SleepTimerPanel({super.key});

  /// Durées proposées, en minutes.
  static const List<int> presetMinutes = [15, 30, 45, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status =
        ref.watch(sleepTimerControllerProvider).value ?? const SleepTimerOff();
    final controller = ref.read(sleepTimerControllerProvider.notifier);
    final countdownTotal = switch (status) {
      SleepTimerCountdown(:final total) => total,
      _ => null,
    };
    final isPreset = presetMinutes.any(
      (minutes) => countdownTotal == Duration(minutes: minutes),
    );

    Future<void> chooseCustom() async {
      final duration = await _askDuration(context);
      if (duration != null) {
        await controller.start(duration);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.bedtime_outlined, color: colors.secondary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                l10n.sleepTimerTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        switch (status) {
          SleepTimerCountdown() => _Countdown(status: status),
          SleepTimerEndOfTrack() => Text(
            l10n.sleepTimerEndOfTrackActive,
            style: theme.textTheme.bodyLarge,
          ),
          SleepTimerOff() => Text(
            l10n.sleepTimerOffBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        },
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in presetMinutes)
              ChoiceChip(
                label: Text(l10n.durationMinutes(minutes)),
                selected: countdownTotal == Duration(minutes: minutes),
                onSelected: (_) =>
                    unawaited(controller.start(Duration(minutes: minutes))),
              ),
            ChoiceChip(
              label: Text(l10n.sleepTimerEndOfTrack),
              selected: status is SleepTimerEndOfTrack,
              onSelected: (_) => unawaited(controller.startAtEndOfTrack()),
            ),
            ChoiceChip(
              label: Text(l10n.sleepTimerCustom),
              selected: countdownTotal != null && !isPreset,
              onSelected: (_) => unawaited(chooseCustom()),
            ),
          ],
        ),
        if (status is! SleepTimerOff) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => unawaited(controller.cancel()),
              icon: const Icon(Icons.timer_off_outlined),
              label: Text(l10n.sleepTimerCancel),
            ),
          ),
        ],
      ],
    );
  }
}

/// Anneau de progression et temps restant.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.status});

  final SleepTimerCountdown status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = LibraryFormat.trackDuration(status.remaining);
    return Row(
      children: [
        SizedBox.square(
          dimension: 72,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 1 - status.progress,
                strokeWidth: 6,
                color: theme.colorScheme.secondary,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              Center(
                child: ExcludeSemantics(
                  child: Text(time, style: theme.textTheme.titleSmall),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            l10n.sleepTimerRemaining(time),
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

/// Choix d'une durée personnalisée (5 min à 3 h, par pas de 5 min).
Future<Duration?> _askDuration(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  var minutes = 20;
  return showDialog<Duration>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final label = LibraryFormat.totalDuration(
          Duration(minutes: minutes),
          l10n,
        );
        return AlertDialog(
          title: Text(l10n.sleepTimerCustomTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Slider(
                value: minutes.toDouble(),
                min: 5,
                max: 180,
                divisions: 35,
                label: label,
                onChanged: (value) => setState(() => minutes = value.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, Duration(minutes: minutes)),
              child: Text(l10n.sleepTimerStart),
            ),
          ],
        );
      },
    ),
  );
}
