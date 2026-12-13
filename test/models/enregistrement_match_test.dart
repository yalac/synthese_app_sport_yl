import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

void main() {
  final EnregistrementMatch match = EnregistrementMatch(
    id: 1,
    sport: Sport.tennis,
    scoreEquipe1: 6,
    scoreEquipe2: 3,
    date: DateTime(2026, 1, 1),
    duree: 95,
    commentaire: 'Bon match',
    sets: [ScoreSet(score1: 6, score2: 3)],
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
    ],
  );

  test('les getters affichent le match', () {
    expect(match.equipeUneGagne, isTrue);
    expect(match.scoreAfficher, '6 - 3');
    expect(match.setsAfficher, '6-3');
    expect(match.nomEquipe(1), 'Yanis');
    expect(match.nomEquipe(2), 'Lina');
    expect(match.nomEquipe(3), '');
  });

  test('toMap ecrit toutes les colonnes', () {
    final Map<String, Object?> map = match.toMap();
    expect(map['sport'], 'tennis');
    expect(map['score1'], 6);
    expect(map['score2'], 3);
    expect(map['date'], '2026-01-01T00:00:00.000');
    expect(map['commentaire'], 'Bon match');
    expect(map['duree'], 95);
    expect(map['sets'], '6-3');
  });

  test('fromMap relit un match', () {
    final EnregistrementMatch? relu = EnregistrementMatch.fromMap(
      {
        'id': 3,
        'sport': 'tennis',
        'score1': 4,
        'score2': 6,
        'date': '2026-01-01T00:00:00.000',
        'sets': '4-6',
        'commentaire': 'Serre',
        'duree': 60,
      },
      joueurs: [Joueur(nom: 'Yanis', equipe: 1)],
    );

    expect(relu, isNotNull);
    expect(relu!.id, 3);
    expect(relu.sport, Sport.tennis);
    expect(relu.scoreEquipe2, 6);
    expect(relu.commentaire, 'Serre');
    expect(relu.duree, 60);
    expect(relu.setsAfficher, '4-6');
  });

  test('fromMap met les valeurs par défaut', () {
    final EnregistrementMatch? relu = EnregistrementMatch.fromMap({
      'sport': 'badminton',
      'score1': 2,
      'score2': 0,
      'date': '2026-01-01T00:00:00.000',
    }, joueurs: []);

    expect(relu!.duree, 0);
    expect(relu.commentaire, '');
    expect(relu.sets, isEmpty);
  });

  test('fromMap renvoie null si le sport est inconnu', () {
    final EnregistrementMatch? relu = EnregistrementMatch.fromMap({
      'sport': 'inconnu',
      'score1': 1,
      'score2': 0,
      'date': '2026-01-01T00:00:00.000',
    }, joueurs: []);

    expect(relu, isNull);
  });

  test('copyWith change les champs donnees', () {
    final EnregistrementMatch copie = match.copyWith(
      scoreEquipe1: 7,
      commentaire: 'Revanche',
    );

    expect(copie.scoreEquipe1, 7);
    expect(copie.commentaire, 'Revanche');
    expect(copie.scoreEquipe2, 3);
    expect(copie.id, 1);
  });
}
