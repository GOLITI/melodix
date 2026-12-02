import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';

/// Fine barre d'état du scan sous l'en-tête : visible pendant un scan ou
/// après un échec, invisible le reste du temps.
class ScanProgressBanner extends ConsumerWidget {
  const ScanProgressBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scan = ref.watch(libraryScanControllerProvider);
    final progress = scan.progress;

    if (progress == null && scan.failure == null) {
      return const SizedBox.shrink();
    }
    if (progress == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 18, color: colors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.scanFailed,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              ),
            ),
            TextButton(
              onPressed: () => unawaited(
                ref
                    .read(libraryScanControllerProvider.notifier)
                    .scan(ScanMode.incremental),
              ),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    final label = switch (progress.phase) {
      ScanPhase.listing => l10n.scanListing,
      ScanPhase.reading => l10n.scanReading(progress.processed, progress.total),
      ScanPhase.finishing => l10n.scanFinishing,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.phase == ScanPhase.reading && progress.total > 0
                ? progress.processed / progress.total
                : null,
            color: colors.secondary,
            backgroundColor: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}
