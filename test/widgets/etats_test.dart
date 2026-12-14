import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

void main() {
  testWidgets('etat affiche le message et l\'icone', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EtatVide(message: 'Aucun match', icone: Icons.sports_tennis),
      ),
    );
    expect(find.text('Aucun match'), findsOneWidget);
    expect(find.byIcon(Icons.sports_tennis), findsOneWidget);
  });

  testWidgets('EtatErreur appelle onReesayer', (WidgetTester tester) async {
    int clics = 0;
    await tester.pumpWidget(
      MaterialApp(home: EtatErreur(onReessayer: () => clics++)),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    expect(clics, 1);
  });

  testWidgets('EtatChargement affiche un indicateur', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: EtatChargement()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
