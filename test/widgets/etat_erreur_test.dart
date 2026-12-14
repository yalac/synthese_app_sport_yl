import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';

void main() {
  testWidgets('affiche l\'icone, le message et le bouton', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EtatErreur(onReessayer: () {})),
      ),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Impossible de charger les données'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('appelle onReessayer au clic', (WidgetTester tester) async {
    int appels = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EtatErreur(onReessayer: () => appels++)),
      ),
    );
    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    expect(appels, 1);
  });
}
