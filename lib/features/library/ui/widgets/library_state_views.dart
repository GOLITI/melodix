import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/usecases/library_scan_preferences.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/settings/controllers/library_settings_controller.dart';

/// État d'une liste vide : chargement pendant un scan, sinon explication
/// pour ajouter de la musique. Défilable pour permettre le
/// rafraîchissement par glissement.
class EmptyLibraryView extends ConsumerWidget {
  const EmptyLibraryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isScanning = ref.watch(
      libraryScanControllerProvider.select((state) => state.isRunning),
    );
    final minDuration =
        ref.watch(minTrackDurationProvider).value ??
        LibraryScanPreferences.defaultMinDuration;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: isScanning
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(l10n.scanListing),
                    ],
                  ),
                )
              : StateMessage(
                  icon: Icons.library_music_outlined,
                  title: l10n.emptyLibraryTitle,
                  body: minDuration == Duration.zero
                      ? l10n.emptyLibraryBodyAll
                      : l10n.emptyLibraryBody(minDuration.inSeconds),
                ),
        ),
      ),
    );
  }
}
