import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';

/// Coquille de l'application : barre d'application et menu latéral.
///
/// Chaque branche de [navigationShell] correspond, dans l'ordre, à une
/// entrée de [_destinations]. Les destinations sont ajoutées avec leur
/// fonctionnalité.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static List<_Destination> _destinations(AppLocalizations l10n) => [
    _Destination(
      label: l10n.navSettings,
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = _destinations(l10n);
    final current = destinations[navigationShell.currentIndex];
    return Scaffold(
      appBar: AppBar(title: Text(current.label)),
      drawer: NavigationDrawer(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          Navigator.of(context).pop();
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final destination in destinations)
            NavigationDrawerDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
        ],
      ),
      body: navigationShell,
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
