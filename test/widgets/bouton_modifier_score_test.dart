import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/bouton_modifier_score.dart';

class MockMatchsProvider extends Mock implements MatchsProvider {}

EnregistrementMatch creerMatch() {
  return EnregistrementMatch(
    id: 1,
    sport: Sport.listTousSports.first,
    scoreEquipe1: 6,
    scoreEquipe2: 2,
    date: DateTime(2026, 1, 10),
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
    ],
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(creerMatch());
  });

  late MockMatchsProvider provider;
  late int modifs;

  setUp(() {
    provider = MockMatchsProvider();
    when(() => provider.modifierMatch(any())).thenAnswer((_) async {});
    modifs = 0;
  });

  Future<void> afficher(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<MatchsProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: BoutonModifierScore(
              match: creerMatch(),
              onModifie: (EnregistrementMatch nouveau) => modifs++,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('ouvre le dialogue', (WidgetTester tester) async {
    await afficher(tester);

    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('annule la modification', (WidgetTester tester) async {
    await afficher(tester);

    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    verifyNever(() => provider.modifierMatch(any()));
    expect(modifs, 0);
  });

  testWidgets('refuse un score non entier', (WidgetTester tester) async {
    await afficher(tester);

    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'abc');
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Nombre entier attendu'), findsOneWidget);
    verifyNever(() => provider.modifierMatch(any()));
  });

  testWidgets('enregistre le nouveau score', (WidgetTester tester) async {
    await afficher(tester);

    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '7');
    await tester.enterText(find.byType(TextField).at(1), '3');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    verify(() => provider.modifierMatch(any())).called(1);
    expect(modifs, 1);
    expect(find.text('Score modifié'), findsOneWidget);
  });
}
