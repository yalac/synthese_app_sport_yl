import 'package:tp3_app_sport_yl/models/enregistrement_match.dart';
import 'package:tp3_app_sport_yl/models/ligne_classement.dart';

List<LigneClassement> calculerClassement(List<EnregistrementMatch> matchs) {
  final Map<String, int> joue = {};
  final Map<String, int> gagner = {};

  for (final match in matchs) {
    final int equipeGagnante = match.EquipeUneGagne ? 1 : 2;

    for (final joueur in match.joueurs) {
      joue[joueur.nom] = (joue[joueur.nom] ?? 0) + 1;

      if (joueur.equipe == equipeGagnante) {
        gagner[joueur.nom] = (gagner[joueur.nom] ?? 0) + 1;
      }
    }
  }

  final List<LigneClassement> classement = [];
  for (final nom in joue.keys) {
    classement.add(
      LigneClassement(
        nom: nom,
        matchJouer: joue[nom]!,
        nombreVictoires: gagner[nom] ?? 0,
      ),
    );
  }

  return classement;
}
