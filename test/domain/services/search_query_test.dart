import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/services/search_query.dart';

void main() {
  test('mots normalisés : minuscules, sans accents ni ponctuation', () {
    expect(searchTokens("  Été  D'OR ! "), ['ete', 'd', 'or']);
    expect(searchTokens('Beyoncé – Halo'), ['beyonce', 'halo']);
    expect(searchTokens('   '), isEmpty);
  });

  test('expression FTS5 : préfixes entre guillemets, combinés en ET', () {
    expect(ftsMatchExpression('ete'), '"ete"*');
    expect(ftsMatchExpression('Get Luc'), '"get"* "luc"*');
    expect(
      ftsMatchExpression('daft', column: SearchColumn.artist),
      'artist : ("daft"*)',
    );
    expect(ftsMatchExpression(' -*" '), isNull);
  });

  test('aucune syntaxe FTS5 de l’utilisateur ne passe', () {
    for (final input in [
      '"',
      'a" OR "b',
      'title:x',
      'NEAR(a b)',
      'a* AND -b',
      '^x',
      '(a',
    ]) {
      final expression = ftsMatchExpression(input);
      if (expression == null) {
        continue;
      }
      // Seuls des mots entre guillemets suivis de * subsistent.
      expect(
        expression,
        matches(RegExp(r'^("[\p{L}\p{N}]+"\* ?)+$', unicode: true)),
        reason: input,
      );
    }
  });
}
