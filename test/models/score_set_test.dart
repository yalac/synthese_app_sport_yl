import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';

void main() {
  test('afficher une equipe gagnante', () {
    ScoreSet set = ScoreSet(score1: 6, score2: 3);

    expect(set.afficher, '6-3');
    expect(set.equipeUneGagnante, isTrue);
    expect(ScoreSet(score1: 2, score2: 4).equipeUneGagnante, isFalse);
  });

  test('encoder joint les sets', () {
    expect(
      ScoreSet.encoder([
        ScoreSet(score1: 6, score2: 3),
        ScoreSet(score1: 4, score2: 6),
      ]),
      '6-3;4-6',
    );
    expect(ScoreSet.encoder([]), '');
  });

  test('decoder lit une chaine valide', () {
    final List<ScoreSet> sets = ScoreSet.decoder('6-3;4-6');

    expect(sets, hasLength(2));
    expect(sets.first.afficher, '6-3');
    expect(sets.last.afficher, '4-6');
  });

  test('decode renvoie une liste vide', () {
    expect(ScoreSet.decoder(null), isEmpty);
    expect(ScoreSet.decoder(''), isEmpty);
    expect(ScoreSet.decoder('abc'), isEmpty);
    expect(ScoreSet.decoder('6'), isEmpty);
  });
}
