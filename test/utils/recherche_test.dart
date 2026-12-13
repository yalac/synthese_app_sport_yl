import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/utils/recherche.dart';

void main() {
  test('normaliser met en minuscule et retire les espaces', () {
    expect(normaliser(' YANIS '), 'yanis');
  });

  test('normaliser retire les accents', () {
    expect(normaliser('Élève'), 'eleve');
    expect(normaliser('ça'), 'ca');
    expect(normaliser('Coeur'), 'coeur');
  });

  test('normaliser garde le texte simple', () {
    expect(normaliser('Lina'), 'lina');
  });
}
