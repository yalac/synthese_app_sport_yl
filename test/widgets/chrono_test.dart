import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/widgets/chrono.dart';

void main() {
  testWidgets('le chrono affiche la duree ecoulee', (
    WidgetTester tester,
  ) async {
    final DateTime debut = DateTime.now().subtract(Duration(seconds: 65));

    await tester.pumpWidget(MaterialApp(home: Chrono(debut: debut)));
    expect(find.text('1 min 5 s'), findsOneWidget);

    await tester.pump(Duration(seconds: 1));
    expect(find.textContaining('1 min'), findsOneWidget);

    await tester.pumpWidget(SizedBox());
  });
}
