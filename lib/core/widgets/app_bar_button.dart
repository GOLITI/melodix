import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Bouton de barre d'application sur fond rond discret : style commun des
/// boutons menu, retour et fermeture.
class AppBarButton extends StatelessWidget {
  const AppBarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: colors.surfaceContainerHigh,
          foregroundColor: colors.onSurface,
          fixedSize: const Size.square(40),
          minimumSize: const Size.square(40),
        ),
        icon: Icon(icon, size: 22),
        onPressed: onPressed,
      ),
    );
  }
}

/// Retour à l'écran précédent ([icon] : flèche par défaut, chevron pour un
/// écran ouvert depuis le bas).
class AppBackButton extends StatelessWidget {
  const AppBackButton({this.icon = Icons.arrow_back, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => AppBarButton(
    icon: icon,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => context.pop(),
  );
}
