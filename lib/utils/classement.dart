import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';

List<LigneClassement> calculerClassement(List<EnregistrementMatch> matchs) {
  final Map<String, int> joue = {};
  final Map<String, int> gagner = {};

  for (final match in matchs) {
    final int equipeGagnante = match.equipeUneGagne ? 1 : 2;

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

  classement.sort((a, b) {
    final int triParVictoires = b.nombreVictoires.compareTo(a.nombreVictoires);

    if (triParVictoires != 0) {
      return triParVictoires;
    }

    final int triParPourcentage = b.pourcentageVictoire.compareTo(
      a.pourcentageVictoire,
    );
    return triParPourcentage != 0 ? triParPourcentage : a.nom.compareTo(b.nom);
  });

  return classement;
}
