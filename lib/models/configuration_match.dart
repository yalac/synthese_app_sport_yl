import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

class ConfigurationMatch {
  const ConfigurationMatch({required this.sport, required this.joueurs});

  final Sport sport;
  final List<Joueur> joueurs;

  List<Joueur> joueursEquipe(int equipe) {
    return joueurs.where((joueur) => joueur.equipe == equipe).toList();
  }

  String nomEquipe(int equipe) {
    final List<String> noms = joueursEquipe(equipe)
        .map((joueur) => joueur.nom)
        .toList();

    return noms.join(' / ');
  }
}
