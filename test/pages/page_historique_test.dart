import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_detail_match.dart';
import 'package:synthese_app_sport_yl/pages/page_historique.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/tri.dart';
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
    required Sport sport,
    required int score1,
    required int score2,
    required DateTime date,
  }) {
    return EnregistrementMatch(
      id: id,
      sport: sport,
      scoreEquipe1: score1,
      scoreEquipe2: score2,
      date: date,
    );
  }

  Widget envelopper() {
    return ChangeNotifierProvider<MatchsProvider>(
      create: (_) => MatchsProvider(),
      child: MaterialApp(home: PageHistorique()),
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

  testWidgets('affiche l\'erreur', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) async => throw Exception('ko'));

    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.byType(EtatErreur), findsOneWidget);
  });

  testWidgets('affiche l\'etat vide', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer((_) async => []);

    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.byType(EtatVide), findsOneWidget);
    expect(find.text('Aucun match enregistré'), findsOneWidget);
  });

  testWidgets('affiche une carte par match', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
        creerMatch(
          id: 2,
          sport: Sport.badminton,
          score1: 2,
          score2: 1,
          date: DateTime(2026, 2, 5),
        ),
      ],
    );
    await tester.pumpWidget(envelopper());
    await tester.pump();

    expect(find.byType(CarteMatch), findsNWidgets(2));
  });

  testWidgets('filtre la liste avec la recherche', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
        creerMatch(
          id: 2,
          sport: Sport.badminton,
          score1: 2,
          score2: 1,
          date: DateTime(2026, 2, 5),
        ),
      ],
    );
    await tester.pumpWidget(envelopper());
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'badminton');
    await tester.pump();
    expect(find.byType(CarteMatch), findsOneWidget);
  });

  testWidgets('aafiche le message quand la recherche ne donne rien', (
    WidgetTester tester,
  ) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
      ],
    );
    await tester.pumpWidget(envelopper());
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(
      find.text('Aucun match ne correspond à ta recherche'),
      findsOneWidget,
    );
  });

  testWidgets('change le tri en score', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
        creerMatch(
          id: 2,
          sport: Sport.badminton,
          score1: 2,
          score2: 1,
          date: DateTime(2026, 2, 5),
        ),
      ],
    );
    await tester.pumpWidget(envelopper());
    await tester.pump();
    await tester.tap(find.byType(DropdownButton<TriHistorique>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Score').last);
    await tester.pumpAndSettle();
    expect(find.byType(CarteMatch), findsNWidgets(2));
    expect(find.text('Score'), findsOneWidget);
  });

  testWidgets('recharge apres une erreur', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) async => throw Exception('ko'));

    await tester.pumpWidget(envelopper());
    await tester.pump();

    await tester.tap(find.text('Réessayer'));
    await tester.pump();

    verify(() => base.lireMatchs()).called(2);
  });

  testWidgets('supprime un match', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
      ],
    );
    when(() => base.supprimerUnMatch(1)).thenAnswer((_) async {});

    await tester.pumpWidget(envelopper());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer ce match ?'), findsOneWidget);

    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    verify(() => base.supprimerUnMatch(1)).called(1);
  });

  testWidgets('annule la suppression', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
      ],
    );

    await tester.pumpWidget(envelopper());
    await tester.pump();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => base.supprimerUnMatch(any()));
  });

  testWidgets('ouvre le detail du match', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(
          id: 1,
          sport: Sport.tennis,
          score1: 6,
          score2: 3,
          date: DateTime(2026, 1, 5),
        ),
      ],
    );

    await tester.pumpWidget(envelopper());
    await tester.pump();

    await tester.tap(find.byType(CarteMatch));
    await tester.pumpAndSettle();

    expect(find.byType(PageDetailMatch), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(find.byType(CarteMatch), findsOneWidget);
  });
}
