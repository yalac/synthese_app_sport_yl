import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';

void main() {
  group('LigneClassement', () {
    test('les défaites valent les match jouer moins les victoires', () {
      LigneClassement ligne = LigneClassement(
        nom: 'Yanis',
        nombreVictoires: 3,
        matchJouer: 5,
      );
      expect(ligne.defaites, 2);
    });

    test('le pourcentage est arrondi', () {
      LigneClassement ligne = LigneClassement(
        nom: 'Yanis',
        nombreVictoires: 2,
        matchJouer: 3,
      );
      expect(ligne.pourcentageVictoire, 67);
    });

    test('le pourcentage et les défaites valent zéro sans match', () {
      LigneClassement ligne = LigneClassement(
        nom: 'Yanis',
        nombreVictoires: 0,
        matchJouer: 0,
      );
      expect(ligne.pourcentageVictoire, 0);
      expect(ligne.defaites, 0);
    });
  });
}
