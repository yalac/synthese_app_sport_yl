import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

void main() {
  ConfigurationMatch config = ConfigurationMatch(
    sport: Sport.tennis,
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
      Joueur(nom: 'Ali', equipe: 1),
    ],
  );

  test('joueursEquipe filtre par equipe', () {
    expect(config.joueursEquipe(1), hasLength(2));
    expect(config.joueursEquipe(2), hasLength(1));
    expect(config.joueursEquipe(3), isEmpty);
  });

  test('nomEquipe joint les noms', () {
    expect(config.nomEquipe(1), 'Yanis / Ali');
    expect(config.nomEquipe(2), 'Lina');
    expect(config.nomEquipe(3), '');
  });

  test('le sport est farde', () {
    expect(config.sport, Sport.tennis);
  });
}
