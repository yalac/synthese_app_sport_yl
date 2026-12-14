import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/pages/page_liste_joueurs.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class MockMatchsProvider extends Mock implements MatchsProvider {}

EnregistrementMatch creerMatch({
  required String equipe1,
  required String equipe2,
}) {
  return EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: 6,
    scoreEquipe2: 2,
    date: DateTime(2026, 1, 10),
    joueurs: [
      Joueur(nom: equipe1, equipe: 1),
      Joueur(nom: equipe2, equipe: 2),
    ],
  );
}

MockMatchsProvider creerProvider({
  List<EnregistrementMatch> matchs = const <EnregistrementMatch>[],
  List<String> catalogue = const <String>[],
}) {
  final MockMatchsProvider provider = MockMatchsProvider();
  when(() => provider.matchs).thenAnswer((_) async => matchs);
  when(() => provider.catalogue).thenAnswer((_) async => catalogue);
  when(() => provider.charger()).thenAnswer((_) async {});
  when(() => provider.rechargerCatalogue()).thenAnswer((_) async {});
  return provider;
}

Future<void> afficher(WidgetTester tester, MockMatchsProvider provider) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<MatchsProvider>.value(
      value: provider,
      child: MaterialApp(home: PageListeJoueurs()),
    ),
  );
}

void main() {
  testWidgets('affiche le chargement', (WidgetTester tester) async {
    final MockMatchsProvider provider = creerProvider();
    when(() => provider.matchs)
        .thenAnswer((_) => Completer<List<EnregistrementMatch>>().future);

    await afficher(tester, provider);
    await tester.pump();

    expect(find.byType(EtatChargement), findsOneWidget);
  });

  testWidgets('affiche l\'erreur et recharge', (WidgetTester tester) async {
    final MockMatchsProvider provider = creerProvider();
    when(() => provider.matchs).thenAnswer((_) async => throw Exception('ko'));
    when(() => provider.catalogue)
        .thenAnswer((_) async => throw Exception('ko'));

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.byType(EtatErreur), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    verify(() => provider.charger()).called(1);
    verify(() => provider.rechargerCatalogue()).called(1);
  });

  testWidgets('affiche le vide sans joueur', (WidgetTester tester) async {
    await afficher(tester, creerProvider());
    await tester.pumpAndSettle();

    expect(find.text('Joueurs'), findsOneWidget);
    expect(find.byType(EtatVide), findsOneWidget);
    expect(find.text('Aucun joueur pour le moment'), findsOneWidget);
  });

  testWidgets('fusionne les matchs et le catalogue', (
    WidgetTester tester,
  ) async {
    final MockMatchsProvider provider = creerProvider(
      matchs: <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
      catalogue: <String>['Yanis', 'Ana'],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    expect(find.text('Yanis'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Lina'), findsNothing);
    expect(find.text('1 match - 1 victoire'), findsOneWidget);
    expect(find.text('0 match - 0 victoire'), findsOneWidget);
  });

  testWidgets('filtre la liste avec la recherche', (WidgetTester tester) async {
    final MockMatchsProvider provider = creerProvider(
      matchs: <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
      catalogue: <String>['Yanis', 'Lina'],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ya');
    await tester.pumpAndSettle();

    expect(find.text('Yanis'), findsOneWidget);
    expect(find.text('Lina'), findsNothing);
  });

  testWidgets('affiche un message si la recherche est vide', (
    WidgetTester tester,
  ) async {
    final MockMatchsProvider provider = creerProvider(
      matchs: <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
      catalogue: <String>['Yanis', 'Lina'],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(
      find.text('Aucun joueur ne correspond à ta recherche'),
      findsOneWidget,
    );
  });

  testWidgets('affiche un point d\'interrogation sans nom', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerProvider(catalogue: <String>['']));
    await tester.pumpAndSettle();

    expect(find.text('?'), findsOneWidget);
  });

  testWidgets('un appui sur un joueur ouvre sa page', (
    WidgetTester tester,
  ) async {
    final MockMatchsProvider provider = creerProvider(
      matchs: <EnregistrementMatch>[
        creerMatch(equipe1: 'Yanis', equipe2: 'Lina'),
      ],
      catalogue: <String>['Yanis', 'Lina'],
    );

    await afficher(tester, provider);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yanis'));
    await tester.pumpAndSettle();

    expect(find.byType(PageJoueur), findsOneWidget);
  });
}
