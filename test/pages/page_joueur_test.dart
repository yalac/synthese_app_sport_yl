import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_detail_match.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/carte_match.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_database_service.dart';

void main() {
  late MockDatabaseService base;

  EnregistrementMatch creerMatch({
    required int id,
    required DateTime date,
    required bool gagne,
  }) {
    return EnregistrementMatch(
      id: id,
      sport: Sport.tennis,
      scoreEquipe1: gagne ? 6 : 2,
      scoreEquipe2: gagne ? 2 : 6,
      date: date,
      joueurs: [
        Joueur(nom: 'Yanis', equipe: 1),
        Joueur(nom: 'Lina', equipe: 2),
      ],
    );
  }

  Widget envelopper() {
    return ChangeNotifierProvider<MatchsProvider>(
      create: (_) => MatchsProvider(),
      child: MaterialApp(
        home: PageJoueur(
          nom: 'Yanis',
          ligne: LigneClassement(
            nom: 'Yanis',
            nombreVictoires: 1,
            matchJouer: 2,
          ),
        ),
      ),
    );
  }

  setUp(() {
    base = MockDatabaseService();
    setupTestLocator(baseDonnees: base);
  });

  testWidgets('affiche le chargement', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) => Completer<List<EnregistrementMatch>>().future);

    await tester.pumpWidget(envelopper());

    expect(find.byType(EtatChargement), findsOneWidget);
  });

  testWidgets('affiche l erreur et recharge', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) async => throw Exception('ko'));

    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.byType(EtatErreur), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();

    verify(() => base.lireMatchs()).called(2);
  });

  testWidgets('affiche le vide sans match', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer((_) async => []);

    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.byType(EtatVide), findsOneWidget);
    expect(find.text('Aucun match pour ce joueur'), findsOneWidget);
  });

  testWidgets('affiche le bilan et la forme', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(id: 1, date: DateTime(2026, 1, 5), gagne: true),
        creerMatch(id: 2, date: DateTime(2026, 2, 5), gagne: false),
      ],
    );

    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.textContaining('2 match joués'), findsOneWidget);
    expect(find.byType(CarteMatch), findsNWidgets(2));
    expect(find.text('V'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
  });

  testWidgets('ouvre un match du joueur', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [creerMatch(id: 1, date: DateTime(2026, 1, 5), gagne: true)],
    );

    await tester.pumpWidget(envelopper());
    await tester.pump();

    await tester.tap(find.byType(CarteMatch));
    await tester.pumpAndSettle();

    expect(find.byType(PageDetailMatch), findsOneWidget);
  });
}
