import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/services/text_normalizer.dart';

void main() {
  group('normalizeText', () {
    test('passe en minuscules et retire accents et ligatures', () {
      expect(normalizeText('Été Œuvre Ça'), 'ete oeuvre ca');
      expect(normalizeText('Straße Ñandú Łódź'), 'strasse nandu lodz');
    });

    test('réduit et retire les espaces superflus', () {
      expect(normalizeText('  Daft \t Punk \n '), 'daft punk');
    });

    test('conserve les caractères sans équivalent', () {
      expect(normalizeText('東京 #1'), '東京 #1');
    });
  });

  group('indexLetterOf', () {
    test('renvoie l’initiale normalisée en majuscule', () {
      expect(indexLetterOf('émilie'), 'E');
      expect(indexLetterOf('Zaz'), 'Z');
    });

    test('renvoie # pour un chiffre, un symbole ou un texte vide', () {
      expect(indexLetterOf('2Pac'), '#');
      expect(indexLetterOf('(Intro)'), '#');
      expect(indexLetterOf(''), '#');
      expect(indexLetterOf('東京'), '#');
    });
  });
}
