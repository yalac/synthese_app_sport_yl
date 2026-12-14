import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/utils/texte.dart';

void main() {
  test('accorde au singulier pour 0 et 1', () {
    expect(accorder(0, 'match', 'matchs'), 'match');
    expect(accorder(1, 'victoire', 'victoires'), 'victoire');
  });

  test('accorde au pluriel au dessus de 1', () {
    expect(accorder(2, 'match', 'matchs'), 'matchs');
    expect(accorder(3, 'victoire', 'victoires'), 'victoires');
  });
}
