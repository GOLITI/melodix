import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';

/// En-tête d'une liste : nombre d'éléments et bouton de tri indiquant le
/// critère et le sens courants.
class LibraryListHeader extends StatelessWidget {
  const LibraryListHeader({
    required this.countLabel,
    required this.sortLabel,
    required this.ascending,
    required this.onSort,
    this.trailing,
    super.key,
  });

  final String countLabel;
  final String sortLabel;
  final bool ascending;
  final VoidCallback onSort;

  /// Action ajoutée après le tri (bouton Filtres des morceaux).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              countLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Tooltip(
            message: l10n.sortTooltip,
            child: TextButton.icon(
              onPressed: onSort,
              icon: Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward),
              label: Text(sortLabel),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
