import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';

void main() {
  group('Sport', () {
    test('la liste contient 5 sport', () {
      expect(Sport.listTousSports.length, 5);
    });

    test('sportParId retrouve un sport connu', () {
      expect(Sport.sportParId('tennis'), Sport.tennis);
      expect(Sport.sportParId('ping-pong'), Sport.pingPong);
    });

    test('sportParId retourne null pour un identifiant inconnu', () {
      expect(Sport.sportParId(''), isNull);
      expect(Sport.sportParId('test'), isNull);
    });
  });
}
