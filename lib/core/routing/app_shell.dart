import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/domain/entities/scan.dart';
import 'package:melodix/features/library/controllers/library_providers.dart';
import 'package:melodix/features/library/controllers/library_scan_controller.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';
import 'package:melodix/features/playback/controllers/player_controller.dart';
import 'package:melodix/features/playback/ui/mini_player.dart';

/// Coquille de l'accueil : tiroir latéral (ouvert par [AppMenuButton]) et
/// mini lecteur en bas des écrans de la bibliothèque.
class AppShell extends ConsumerWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  static final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  /// Ouvre le tiroir latéral.
  static void openDrawer() => _scaffoldKey.currentState?.openDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(skippedTrackProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.trackSkipped(value.title))),
          );
      }
    });
    return Scaffold(
      key: _scaffoldKey,
      drawer: const _AppDrawer(),
      body: child,
      bottomNavigationBar: const SafeArea(top: false, child: MiniPlayer()),
    );
  }
}

/// Bouton d'ouverture du tiroir, en tête de l'accueil.
class AppMenuButton extends StatelessWidget {
  const AppMenuButton({super.key});

  @override
  Widget build(BuildContext context) => AppBarButton(
    icon: Icons.menu_rounded,
    tooltip: AppLocalizations.of(context).openMenu,
    onPressed: AppShell.openDrawer,
  );
}

/// Tiroir latéral : état de la bibliothèque, favoris, paramètres et
/// analyse complète. Les sections futures (listes…) s'y ajoutent.
class _AppDrawer extends ConsumerWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final summary = ref.watch(librarySummaryProvider).value;
    final lastScan = ref.watch(lastLibraryScanProvider).value;
    final isScanning = ref.watch(
      libraryScanControllerProvider.select((state) => state.isRunning),
    );
    final unavailable = summary?.unavailableCount ?? 0;

    void close() => Navigator.of(context).pop();

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.graphic_eq, color: colors.secondary),
                      const SizedBox(width: 12),
                      Text(l10n.appTitle, style: theme.textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.trackCount(summary?.trackCount ?? 0),
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    lastScan == null
                        ? l10n.scanNever
                        : l10n.scanLastAt(
                            LibraryFormat.dateTime(lastScan, context),
                          ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (unavailable > 0)
                    Text(
                      l10n.unavailableCount(unavailable),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                ],
              ),
            ),
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: Text(l10n.navFavorites),
              onTap: () {
                close();
                unawaited(context.push(AppRoutes.favorites));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.navSettings),
              onTap: () {
                close();
                unawaited(context.push(AppRoutes.settings));
              },
            ),
            ListTile(
              leading: const Icon(Icons.manage_search),
              title: Text(l10n.scanFull),
              subtitle: Text(l10n.scanFullHint),
              enabled: !isScanning,
              onTap: () {
                close();
                unawaited(
                  ref
                      .read(libraryScanControllerProvider.notifier)
                      .scan(ScanMode.full),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
