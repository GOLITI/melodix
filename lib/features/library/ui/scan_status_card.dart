import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/ui/duplicates_sheet.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

/// Carte d'état de la bibliothèque : progression du scan en temps réel, ou
/// chiffres clés et date du dernier scan ; signale doublons et fichiers
/// indisponibles.
class ScanStatusCard extends ConsumerWidget {
  const ScanStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scan = ref.watch(libraryScanControllerProvider);
    final summary = ref.watch(librarySummaryProvider).value;
    final lastScan = ref.watch(lastLibraryScanProvider).value;
    final duplicates = ref.watch(libraryDuplicatesProvider).value ?? const [];
    final progress = scan.progress;

    final String title;
    final String subtitle;
    if (progress != null) {
      title = switch (progress.phase) {
        ScanPhase.listing => l10n.scanListing,
        ScanPhase.reading => l10n.scanReading(
          progress.processed,
          progress.total,
        ),
        ScanPhase.finishing => l10n.scanFinishing,
      };
      subtitle = l10n.trackCount(summary?.trackCount ?? 0);
    } else {
      title = l10n.trackCount(summary?.trackCount ?? 0);
      subtitle = scan.failure != null
          ? l10n.scanFailed
          : lastScan == null
          ? l10n.scanNever
          : l10n.scanLastAt(LibraryFormat.dateTime(lastScan, context));
    }

    final unavailable = summary?.unavailableCount ?? 0;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium + 8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: Icon(
                    scan.failure != null && progress == null
                        ? Icons.error_outline
                        : Icons.folder_special_outlined,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scan.failure != null && progress == null
                              ? colors.error
                              : colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.scanRefresh,
                  onPressed: progress != null
                      ? null
                      : () => unawaited(
                          ref
                              .read(libraryScanControllerProvider.notifier)
                              .scan(ScanMode.incremental),
                        ),
                  icon: const Icon(Icons.sync),
                ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: LinearProgressIndicator(
                  value:
                      progress.phase == ScanPhase.reading && progress.total > 0
                      ? progress.processed / progress.total
                      : null,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
            if (duplicates.isNotEmpty || unavailable > 0) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (duplicates.isNotEmpty)
                    ActionChip(
                      avatar: const Icon(Icons.content_copy_outlined),
                      label: Text(l10n.duplicatesChip(duplicates.length)),
                      onPressed: () => unawaited(showDuplicatesSheet(context)),
                    ),
                  if (unavailable > 0)
                    Chip(
                      avatar: const Icon(Icons.link_off),
                      label: Text(l10n.unavailableCount(unavailable)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
