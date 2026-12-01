import 'package:melodix/domain/entities/track.dart';

/// Doublons logiques : morceaux de fichiers différents ayant le même titre,
/// le même artiste et la même durée (à la seconde près).
///
/// Ils sont signalés à l'utilisateur, jamais supprimés automatiquement.
final class DuplicateGroup {
  const DuplicateGroup(this.tracks);

  /// Au moins deux morceaux.
  final List<Track> tracks;

  Track get first => tracks.first;
}
