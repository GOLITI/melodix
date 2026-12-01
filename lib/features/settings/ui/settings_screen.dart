import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';
import 'package:melodix/features/settings/ui/theme_selector.dart';

/// Écran des paramètres (section Apparence en F0).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: AsyncValueView(
        value: ref.watch(themeControllerProvider),
        onRetry: () => ref.invalidate(themeControllerProvider),
        data: (preference) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.settingsAppearanceSection,
                style: textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.settingsThemeLabel, style: textTheme.bodyLarge),
            const SizedBox(height: 8),
            ThemeSelector(
              selected: preference,
              onSelected: (selection) => unawaited(
                ref.read(themeControllerProvider.notifier).select(selection),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
