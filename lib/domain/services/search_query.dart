import 'package:melodix/domain/services/text_normalizer.dart';

/// Colonne de l'index plein texte `tracks_fts` à laquelle limiter une
/// recherche.
enum SearchColumn { title, artist, album }

/// Mots d'une saisie de recherche : minuscules, sans accents, réduits aux
/// lettres et chiffres (« Été  d'or ! » → `ete`, `d`, `or`).
List<String> searchTokens(String input) =>
    normalizeText(input)
        .split(_separators)
        .where((token) => token.isNotEmpty)
        .toList(growable: false);

/// Expression FTS5 sûre pour [input] : chaque mot est mis entre guillemets
/// et cherché par préfixe (`"ete"*`), les mots sont combinés en ET. Comme
/// les mots ne contiennent que des lettres et des chiffres, aucun opérateur
/// ni guillemet de l'utilisateur ne peut atteindre FTS5 (pas d'injection).
///
/// [column] limite la recherche à une colonne. Retourne `null` si la saisie
/// ne contient aucun mot.
String? ftsMatchExpression(String input, {SearchColumn? column}) {
  final tokens = searchTokens(input);
  if (tokens.isEmpty) {
    return null;
  }
  final expression = tokens.map((token) => '"$token"*').join(' ');
  return column == null ? expression : '${column.name} : ($expression)';
}

/// Tout ce qui n'est ni une lettre ni un chiffre sépare deux mots.
final RegExp _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
