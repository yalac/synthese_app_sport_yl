import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class MockMatchsProvider extends Mock implements MatchsProvider {}

EnregistrementMatch creerMatch({
  required String equipe1,
  required String equipe2,
  int scoreEquipe1 = 6,
  int scoreEquipe2 = 2,
}) {
  return EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: scoreEquipe1,
    scoreEquipe2: scoreEquipe2,
    date: DateTime(2026, 1, 10),
    joueurs: [
      Joueur(nom: equipe1, equipe: 1),
      Joueur(nom: equipe2, equipe: 2),
    ],
  );
}

Future<void> afficher(
  WidgetTester tester,
  MockMatchsProvider provider, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<MatchsProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: PageClassement(),
      ),
    ),
  );
}

void main() {
  testWidgets('affiche le chargement', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs)
        .thenAnswer((_) => Completer<List<EnregistrementMatch>>().future);

    await afficher(tester, provider);
    await tester.pump();

    expect(find.byType(EtatChargement), findsOneWidget);
  });

  testWidgets('affiche l\'erreur et recharge', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs).thenAnswer((_) async => throw Exception('ko'));
    when(() => provider.charger()).thenAnswer((_) async {});

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.byType(EtatErreur), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    verify(() => provider.charger()).called(1);
  });

  testWidgets('affiche le vide sans match', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs)
        .thenAnswer((_) async => <EnregistrementMatch>[]);

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.byType(EtatVide), findsOneWidget);
    expect(find.text('Aucun match joué pour le moment'), findsOneWidget);
  });

  testWidgets('ignore les matchs sans joueur', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs).thenAnswer(
      (_) async => <EnregistrementMatch>[
        EnregistrementMatch(
          sport: Sport.listTousSports.first,
          scoreEquipe1: 6,
          scoreEquipe2: 2,
          date: DateTime(2026, 1, 10),
        ),
      ],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.byType(EtatVide), findsOneWidget);
  });

  testWidgets('affiche le tableau du classement', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs).thenAnswer(
      (_) async => <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
        creerMatch(equipe1: 'Yanis', equipe2: 'Ana'),
      ],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.text('Classement'), findsOneWidget);
    expect(find.text('#'), findsOneWidget);
    expect(find.text('Joueur'), findsOneWidget);
    expect(find.text('J'), findsOneWidget);
    expect(find.text('V'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(find.text('Yanis'), findsOneWidget);
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('affiche le tableau en mode sombre', (WidgetTester tester) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs).thenAnswer(
      (_) async => <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
    );

    await afficher(tester, provider, brightness: Brightness.dark);
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Yanis'), findsOneWidget);
  });

  testWidgets('un appui sur une ligne ouvre le joueur', (
    WidgetTester tester,
  ) async {
    final MockMatchsProvider provider = MockMatchsProvider();
    when(() => provider.matchs).thenAnswer(
      (_) async => <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lina'));
    await tester.pumpAndSettle();

    expect(find.byType(PageJoueur), findsOneWidget);
  });
}
