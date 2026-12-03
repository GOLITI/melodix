import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/core/widgets/async_value_view.dart';
import 'package:melodix/data/datasources/system/app_info.dart';
import 'package:melodix/domain/usecases/library_scan_preferences.dart';
import 'package:melodix/features/settings/controllers/library_settings_controller.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';
import 'package:melodix/features/settings/ui/theme_selector.dart';

/// Écran des paramètres : thème, bibliothèque (durée minimale, dossiers
/// exclus, morceaux masqués), audio, à propos.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
            _SectionTitle(l10n.settingsThemeLabel),
            const SizedBox(height: 8),
            ThemeSelector(
              selected: preference,
              onSelected: (selection) => unawaited(
                ref.read(themeControllerProvider.notifier).select(selection),
              ),
            ),
            const SizedBox(height: 24),
            _SectionTitle(l10n.settingsLibraryLabel),
            const _MinDurationSetting(),
            const _ExcludedFoldersTile(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(l10n.hiddenTracksTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.hiddenTracks)),
            ),
            const SizedBox(height: 24),
            _SectionTitle(l10n.settingsAudioLabel),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.graphic_eq),
              title: Text(l10n.equalizerTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(context.push(AppRoutes.equalizer)),
            ),
            const SizedBox(height: 24),
            _SectionTitle(l10n.settingsAboutLabel),
            const _VersionTile(),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Durée minimale d'un morceau : Aucune, 10 s, 30 s, 60 s.
class _MinDurationSetting extends ConsumerWidget {
  const _MinDurationSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected =
        ref.watch(minTrackDurationProvider).value ??
        LibraryScanPreferences.defaultMinDuration;
    final messenger = ScaffoldMessenger.of(context);

    Future<void> select(Duration duration) async {
      try {
        await ref
            .read(librarySettingsProvider.notifier)
            .setMinDuration(duration);
      } on Failure {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsError)));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsMinDurationTitle, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 2),
          Text(
            l10n.settingsMinDurationBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<Duration>(
            showSelectedIcon: false,
            segments: [
              for (final duration in LibraryScanPreferences.minDurationChoices)
                ButtonSegment(
                  value: duration,
                  label: Text(
                    duration == Duration.zero
                        ? l10n.settingsMinDurationNone
                        : l10n.settingsSeconds(duration.inSeconds),
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
            ],
            selected: {selected},
            onSelectionChanged: (selection) =>
                unawaited(select(selection.single)),
          ),
        ],
      ),
    );
  }
}

class _ExcludedFoldersTile extends ConsumerWidget {
  const _ExcludedFoldersTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(excludedFoldersProvider).value?.paths.length ?? 0;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.folder_off_outlined),
      title: Text(l10n.excludedFoldersTitle),
      subtitle: Text(l10n.excludedFoldersCount(count)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(context.push(AppRoutes.excludedFolders)),
    );
  }
}

/// Version de l'application.
class _VersionTile extends ConsumerWidget {
  const _VersionTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value ?? '';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.info_outline),
      title: Text(AppLocalizations.of(context).settingsVersion(version)),
    );
  }
}
