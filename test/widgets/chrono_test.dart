import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/widgets/chrono.dart';

void main() {
  testWidgets('le chrono affiche la duree ecoulee', (
    WidgetTester tester,
  ) async {
    final DateTime debut = DateTime.now().subtract(Duration(seconds: 65));
    await tester.pumpWidget(MaterialApp(home: Chrono(debut: debut)));
    expect(find.text('1min 5s'), findsOneWidget);
    await tester.pumpWidget(SizedBox());
  });
}
