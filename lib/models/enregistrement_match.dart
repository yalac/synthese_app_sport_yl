import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

class EnregistrementMatch {
  const EnregistrementMatch({
    this.id,
    this.joueurs = const [],
    required this.sport,
    required this.scoreEquipe1,
    required this.scoreEquipe2,
    required this.date,
  });

  final int? id;
  final List<Joueur> joueurs;
  final Sport sport;
  final int scoreEquipe1;
  final int scoreEquipe2;
  final DateTime date;

  bool get equipeUneGagne => scoreEquipe1 > scoreEquipe2;
  String get scoreAfficher => '$scoreEquipe1 - $scoreEquipe2';

  String nomEquipe(int equipe) {
    final List<String> noms = joueurs
        .where((joueur) => joueur.equipe == equipe)
        .map((joueur) => joueur.nom)
        .toList();

    return noms.join(' / ');
  }

  Map<String, Object?> toMap() {
    return {
      'sport': sport.id,
      'score1': scoreEquipe1,
      'score2': scoreEquipe2,
      'date': date.toIso8601String(),
    };
  }
}
