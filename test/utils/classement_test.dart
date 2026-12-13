import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/utils/classement.dart';

EnregistrementMatch creerMatch({
  required int score1,
  required int score2,
  required List<String> equipe1,
  required List<String> equipe2,
}) {
  return EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: score1,
    scoreEquipe2: score2,
    date: DateTime(2026, 1, 1),
    joueurs: [
      for (final String nom in equipe1) Joueur(nom: nom, equipe: 1),
      for (final String nom in equipe2) Joueur(nom: nom, equipe: 2),
    ],
  );
}

void main() {
  group('calculerClassement', () {
    test('une liste vide donne un classement vide', () {
      expect(calculerClassement(<EnregistrementMatch>[]), isEmpty);
    });

    test('le vainqueur prend une victoire et le perdant zéro', () {
      final List<LigneClassement> lignes = calculerClassement([
        creerMatch(score1: 6, score2: 3, equipe1: ['Yanis'], equipe2: ['Lina']),
      ]);

      expect(lignes.length, 2);
      expect(lignes.first.nom, 'Yanis');
      expect(lignes.first.nombreVictoires, 1);
      expect(lignes.first.matchJouer, 1);
      expect(lignes.last.nom, 'Lina');
      expect(lignes.last.nombreVictoires, 0);
      expect(lignes.last.defaites, 1);
    });

    test('chaque joueur compte un match par match jouer', () {
      final List<LigneClassement> lignes = calculerClassement([
        creerMatch(score1: 6, score2: 0, equipe1: ['Yanis'], equipe2: ['Line']),
        creerMatch(score1: 6, score2: 2, equipe1: ['Yanis'], equipe2: ['Line']),
      ]);

      final LigneClassement yanis = lignes.firstWhere(
        (LigneClassement ligne) => ligne.nom == 'Yanis',
      );

      expect(yanis.matchJouer, 2);
      expect(yanis.nombreVictoires, 2);
      expect(yanis.pourcentageVictoire, 100);
    });

    test('le tri va par victoires, puis pourcentage, puis nom', () {
      final List<LigneClassement> lignes = calculerClassement([
        creerMatch(score1: 6, score2: 0, equipe1: ['A'], equipe2: ['C']),
        creerMatch(score1: 6, score2: 0, equipe1: ['C'], equipe2: ['D']),
        creerMatch(score1: 6, score2: 0, equipe1: ['B'], equipe2: ['E']),
      ]);

      expect(
        lignes.map((LigneClassement ligne) => ligne.nom).toList(),
        <String>['A', 'B', 'C', 'D', 'E'],
      );
    });
  });
}
