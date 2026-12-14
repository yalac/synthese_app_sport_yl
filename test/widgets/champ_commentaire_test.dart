import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/champ_commentaire.dart';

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

  setUp(() {
    provider = MockMatchsProvider();
    when(() => provider.modifierMatch(any())).thenAnswer((_) async {});
  });

  Future<void> afficher(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<MatchsProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(body: ChampCommentaire(match: creerMatch())),
        ),
      ),
    );
  }

  testWidgets('affiche le champ', (WidgetTester tester) async {
    await afficher(tester);

    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('enregistre le commentaire', (WidgetTester tester) async {
    await afficher(tester);

    await tester.enterText(find.byType(TextField), 'Beau match');
    await tester.tap(find.text('Enregistrer le commentaire'));
    await tester.pumpAndSettle();

    verify(() => provider.modifierMatch(any())).called(1);
    expect(find.text('Commentaire enregistré'), findsOneWidget);
  });
}
