/// Normalise un texte pour le tri et la recherche : minuscules, sans
/// accents ni ligatures, espaces réduits.
String normalizeText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_foldings[char] ?? char);
  }
  return buffer.toString().trim().replaceAll(_whitespace, ' ');
}

/// Première lettre d'un libellé (initiale de l'avatar d'un artiste) : `A` à `Z`, ou
/// `#` pour un chiffre, un symbole ou un libellé vide.
String indexLetterOf(String label) {
  final normalized = normalizeText(label);
  if (normalized.isEmpty) {
    return '#';
  }
  final first = normalized[0].toUpperCase();
  return first.compareTo('A') >= 0 && first.compareTo('Z') <= 0 ? first : '#';
}

final RegExp _whitespace = RegExp(r'\s+');

const Map<String, String> _foldings = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ā': 'a',
  'æ': 'ae',
  'ç': 'c',
  'č': 'c',
  'ć': 'c',
  'ď': 'd',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ē': 'e',
  'ě': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ī': 'i',
  'ł': 'l',
  'ñ': 'n',
  'ń': 'n',
  'ň': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ō': 'o',
  'œ': 'oe',
  'ř': 'r',
  'š': 's',
  'ś': 's',
  'ß': 'ss',
  'ť': 't',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ū': 'u',
  'ů': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'ž': 'z',
  'ź': 'z',
  'ż': 'z',
};
