import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/theme/app_theme.dart';

/// Pochette issue du cache disque, décodée à la taille affichée (mémoire
/// et défilement fluides). Une image de remplacement s'affiche si la
/// pochette manque ou est illisible.
class Artwork extends StatelessWidget {
  const Artwork({
    required this.path,
    this.size,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppRadius.small),
    ),
    this.circular = false,
    this.placeholderIcon = Icons.music_note,
    this.placeholderColor,
    super.key,
  });

  final String? path;

  /// Côté en pixels logiques ; à défaut, la largeur disponible.
  final double? size;
  final BorderRadius borderRadius;
  final bool circular;
  final IconData placeholderIcon;

  /// Couleur de l'icône de remplacement (par défaut `onSurfaceVariant`).
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    final fixedSize = size;
    if (fixedSize != null) {
      return SizedBox.square(
        dimension: fixedSize,
        child: _clip(_image(context, fixedSize)),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => AspectRatio(
        aspectRatio: 1,
        child: _clip(_image(context, constraints.maxWidth)),
      ),
    );
  }

  Widget _clip(Widget child) => circular
      ? ClipOval(child: child)
      : ClipRRect(borderRadius: borderRadius, child: child);

  Widget _image(BuildContext context, double logicalSize) {
    final placeholder = _Placeholder(
      icon: placeholderIcon,
      size: logicalSize,
      color: placeholderColor,
    );
    final file = path;
    if (file == null) {
      return placeholder;
    }
    final cacheSize = (logicalSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    return Image.file(
      File(file),
      fit: BoxFit.cover,
      cacheWidth: cacheSize > 0 ? cacheSize : null,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.size, this.color});

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          icon,
          size: size.isFinite ? size * 0.45 : 48,
          color: color ?? colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
