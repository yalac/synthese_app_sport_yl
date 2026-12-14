import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/widgets/equipe.dart';

void main() {
  testWidgets('Equipe affiche le nom et le score', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Equipe(nom: 'Yanis', score: 6, plus: () {}, moins: () {}),
        ),
      ),
    );
    expect(find.text('Yanis'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('les boutons appellent les callbacks', (
    WidgetTester tester,
  ) async {
    int plus = 0;
    int moins = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Equipe(
            nom: 'Yanis',
            score: 0,
            plus: () => plus++,
            moins: () => moins++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('+1'));
    await tester.tap(find.text('-1'));
    await tester.pump();

    expect(plus, 1);
    expect(moins, 1);
  });

  testWidgets('grisé quand plusActif est faux', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Equipe(
            nom: 'Yanis',
            score: 15,
            plus: () {},
            moins: () {},
            plusActif: false,
          ),
        ),
      ),
    );

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '+1'),
    );

    expect(bouton.onPressed, isNull);
  });
}
