import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/theme_preference.dart';

/// Choix du thème : système, clair ou sombre.
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ThemePreference selected;
  final ValueChanged<ThemePreference> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<ThemePreference>(
      segments: [
        ButtonSegment(
          value: ThemePreference.system,
          icon: const Icon(Icons.brightness_auto_outlined),
          label: _label(l10n.themeSystem),
        ),
        ButtonSegment(
          value: ThemePreference.light,
          icon: const Icon(Icons.light_mode_outlined),
          label: _label(l10n.themeLight),
        ),
        ButtonSegment(
          value: ThemePreference.dark,
          icon: const Icon(Icons.dark_mode_outlined),
          label: _label(l10n.themeDark),
        ),
      ],
      // Format compact (icône 16, texte 12, sans coche : la couleur indique
      // la sélection) : les trois choix tiennent entiers sur une ligne, même
      // sur un écran de 360 points.
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        iconSize: 16,
        textStyle: Theme.of(context).textTheme.labelMedium,
        // Compact en largeur seulement : cible tactile de 48 points.
        visualDensity: const VisualDensity(
          horizontal: VisualDensity.minimumDensity,
        ),
      ),
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.single),
    );
  }

  static Widget _label(String text) => Text(text, maxLines: 1, softWrap: false);
}
