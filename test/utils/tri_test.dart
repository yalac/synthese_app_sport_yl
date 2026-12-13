import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/utils/tri.dart';

void main() {
  final EnregistrementMatch ancien = EnregistrementMatch(
    sport: Sport.tennis,
    scoreEquipe1: 2,
    scoreEquipe2: 0,
    date: DateTime(2026, 1, 1),
  );

  final EnregistrementMatch recent = EnregistrementMatch(
    sport: Sport.tennis,
    scoreEquipe1: 6,
    scoreEquipe2: 4,
    date: DateTime(2026, 2, 1),
  );

  test('trier par score met le plus haut total en premier', () {
    final List<EnregistrementMatch> tries = trierMatchs([
      ancien,
      recent,
    ], TriHistorique.date);

    expect(tries.first, recent);
    expect(tries.last, ancien);
  });

  test('trier par score met le plus haut total en premier', () {
    final List<EnregistrementMatch> tries = trierMatchs([
      ancien,
      recent,
    ], TriHistorique.score);

    expect(tries.first, recent);
  });

  test('la liste d\'origine ne change pas', () {
    final List<EnregistrementMatch> liste = [ancien, recent];
    trierMatchs(liste, TriHistorique.date);
    expect(liste.first, ancien);
  });
}
