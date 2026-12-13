import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/utils/format.dart';

void main() {
  test('formaterDate complete jour et mois', () {
    expect(formaterDate(DateTime(2026, 3, 7)), '07/03/2026');
    expect(formaterDate(DateTime(2026, 11, 25)), '25/11/2026');
  });

  test('formaterDuree sous une minute', () {
    expect(formaterDuree(0), '0 s');
    expect(formaterDuree(45), '45 s');
  });

  test('formaterDuree aveec minutes', () {
    expect(formaterDuree(60), '1 min 0 s');
    expect(formaterDuree(95), '1 min 35 s');
  });
}
