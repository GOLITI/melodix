import 'package:melodix/domain/services/text_normalizer.dart';

/// Clé d'un doublon logique : même titre, même artiste (sans tenir compte
/// de la casse ni des accents) et même durée à la seconde près.
String logicalTrackKey({
  required String title,
  required String artist,
  required Duration duration,
}) =>
    '${normalizeText(title)}\u0000${normalizeText(artist)}\u0000'
    '${(duration.inMilliseconds + 500) ~/ 1000}';
