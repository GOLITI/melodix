import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';
import 'package:melodix/features/settings/ui/theme_selector.dart';

/// Écran des paramètres : apparence, morceaux masqués, égaliseur.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.navSettings),
      ),
      body: AsyncValueView(
        value: ref.watch(themeControllerProvider),
        onRetry: () => ref.invalidate(themeControllerProvider),
        data: (preference) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(l10n.settingsThemeLabel, style: textTheme.titleSmall),
            ),
            const SizedBox(height: 8),
            ThemeSelector(
              selected: preference,
              onSelected: (selection) => unawaited(
                ref.read(themeControllerProvider.notifier).select(selection),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                l10n.settingsLibraryLabel,
                style: textTheme.titleSmall,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(l10n.hiddenTracksTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.hiddenTracks)),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(l10n.settingsAudioLabel, style: textTheme.titleSmall),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.graphic_eq),
              title: Text(l10n.equalizerTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.equalizer)),
            ),
          ],
        ),
      ),
    );
  }
}
