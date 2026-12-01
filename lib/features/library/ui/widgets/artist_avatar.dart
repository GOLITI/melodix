import 'package:material_ui/material_ui.dart';

import 'package:melodix/domain/entities/artist.dart';
import 'package:melodix/domain/services/text_normalizer.dart';
import 'package:melodix/features/library/ui/widgets/artwork.dart';

/// Avatar rond d'un artiste : pochette d'un de ses albums, sinon son
/// initiale.
class ArtistAvatar extends StatelessWidget {
  const ArtistAvatar({required this.artist, required this.size, super.key});

  final Artist artist;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (artist.artworkPath != null) {
      return Artwork(path: artist.artworkPath, size: size, circular: true);
    }
    final colors = Theme.of(context).colorScheme;
    final letter = indexLetterOf(artist.name);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: colors.tertiaryContainer,
        foregroundColor: colors.onTertiaryContainer,
        child: letter == '#'
            ? Icon(Icons.person, size: size * 0.5)
            : Text(letter, style: TextStyle(fontSize: size * 0.4)),
      ),
    );
  }
}
