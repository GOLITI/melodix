import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/domain/entities/sleep_timer.dart';
import 'package:melodix/features/audio_effects/controllers/sleep_timer_controller.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_sheet.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Pastille du lecteur quand un minuteur de sommeil tourne : temps restant
/// (ou « Fin du morceau »). La toucher ouvre le minuteur.
class SleepTimerBadge extends ConsumerWidget {
  const SleepTimerBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = switch (ref.watch(sleepTimerControllerProvider).value) {
      SleepTimerCountdown(:final remaining) => LibraryFormat.trackDuration(
        remaining,
      ),
      SleepTimerEndOfTrack() => l10n.sleepTimerEndOfTrack,
      SleepTimerOff() || null => null,
    };
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      button: true,
      label: l10n.sleepTimerBadge(text),
      excludeSemantics: true,
      child: Material(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.small),
          onTap: () => unawaited(showSleepTimerSheet(context)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bedtime_outlined,
                  size: 16,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
