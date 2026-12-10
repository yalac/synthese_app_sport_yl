import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

class EnregistrementMatch {
  const EnregistrementMatch({
    this.id,
    this.joueurs = const [],
    this.sets = const [],
    this.commentaire = '',
    required this.sport,
    required this.scoreEquipe1,
    required this.scoreEquipe2,
    required this.date,
    this.duree = 0,
  });

  final int? id;
  final List<Joueur> joueurs;
  final List<ScoreSet> sets;
  final Sport sport;
  final int scoreEquipe1;
  final int scoreEquipe2;
  final DateTime date;
  final int duree;
  final String commentaire;

  bool get equipeUneGagne => scoreEquipe1 > scoreEquipe2;
  String get scoreAfficher => '$scoreEquipe1 - $scoreEquipe2';
  String get setsAfficher =>
      sets.map((ScoreSet set) => set.afficher).join(', ');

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
      'commentaire': commentaire,
      'duree': duree,
      'sets': ScoreSet.encoder(sets),
    };
  }

  static EnregistrementMatch? fromMap(
    Map<String, Object?> map, {
    required List<Joueur> joueurs,
  }) {
    final Sport? sport = Sport.sportParId(map['sport'] as String);

    if (sport == null) {
      return null;
    }

    return EnregistrementMatch(
      id: map['id'] as int?,
      sport: sport,
      scoreEquipe1: map['score1'] as int,
      scoreEquipe2: map['score2'] as int,
      date: DateTime.parse(map['date'] as String),
      duree: (map['duree'] as int?) ?? 0,
      joueurs: joueurs,
      sets: ScoreSet.decoder(map['sets'] as String?),
      commentaire: map['commentaire'] as String? ?? '',
    );
  }

  EnregistrementMatch copyWith({
    int? id,
    List<Joueur>? joueurs,
    List<ScoreSet>? sets,
    Sport? sport,
    int? scoreEquipe1,
    int? scoreEquipe2,
    DateTime? date,
    int? duree,
    String? commentaire,
  }) {
    return EnregistrementMatch(
      id: id ?? this.id,
      joueurs: joueurs ?? this.joueurs,
      sets: sets ?? this.sets,
      sport: sport ?? this.sport,
      scoreEquipe1: scoreEquipe1 ?? this.scoreEquipe1,
      scoreEquipe2: scoreEquipe2 ?? this.scoreEquipe2,
      date: date ?? this.date,
      duree: duree ?? this.duree,
      commentaire: commentaire ?? this.commentaire,
    );
  }
}
