import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_creation.dart';
import 'package:synthese_app_sport_yl/pages/page_match.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class MockJoueursProvider extends Mock implements JoueursProvider {}

class MockMatchsProvider extends Mock implements MatchsProvider {}

class MockPreferencesProvider extends Mock implements PreferencesProvider {}

class FakeEnregistrementMatch extends Fake implements EnregistrementMatch {}

EnregistrementMatch creerResultat() {
  return EnregistrementMatch(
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

MockJoueursProvider creerJoueurs() {
  final MockJoueursProvider joueurs = MockJoueursProvider();
  when(() => joueurs.joueurs)
      .thenAnswer((_) async => <String>['Yanis', 'Lina']);
  when(() => joueurs.ajouter(any())).thenAnswer((_) async {});
  return joueurs;
}

MockMatchsProvider creerMatchs(EnregistrementMatch resultat) {
  final MockMatchsProvider matchs = MockMatchsProvider();
  int appels = 0;
  when(() => matchs.matchs).thenAnswer((_) async {
    appels++;
    return appels < 2
        ? <EnregistrementMatch>[resultat.copyWith(id: 7)]
        : <EnregistrementMatch>[resultat.copyWith(id: 1)];
  });
  when(() => matchs.ajouter(any())).thenAnswer((_) async => 1);
  when(() => matchs.supprimerUn(1)).thenAnswer((_) async {});
  return matchs;
}

MockPreferencesProvider creerPrefs({String pseudo = 'Yanis'}) {
  final MockPreferencesProvider prefs = MockPreferencesProvider();
  when(() => prefs.pseudo).thenReturn(pseudo);

  when(() => prefs.sport).thenReturn(Sport.listTousSports.first.id);
  when(() => prefs.charger()).thenAnswer((_) async {});
  return prefs;
}

Future<void> afficher(
  WidgetTester tester,
  MockJoueursProvider joueurs,
  MockMatchsProvider matchs,
  MockPreferencesProvider prefs,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<JoueursProvider>.value(value: joueurs),
        ChangeNotifierProvider<MatchsProvider>.value(value: matchs),
        ChangeNotifierProvider<PreferencesProvider>.value(value: prefs),
      ],
      child: MaterialApp(home: PageCreation()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeEnregistrementMatch());
  });

  testWidgets('affiche les champs du match', (WidgetTester tester) async {
    await afficher(
      tester,
      creerJoueurs(),
      creerMatchs(creerResultat()),
      creerPrefs(),
    );

    expect(find.text('Nouveau match'), findsOneWidget);
    expect(find.text('Sport'), findsOneWidget);
    expect(find.text('Equipe 1'), findsOneWidget);
    expect(find.text('Equipe 2'), findsOneWidget);
    expect(find.text('Nouveau joueur'), findsOneWidget);
    expect(find.text('Yanis'), findsOneWidget);
  });

  testWidgets('desactive demarrer sans deux equipes', (
    WidgetTester tester,
  ) async {
    await afficher(
      tester,
      creerJoueurs(),
      creerMatchs(creerResultat()),
      creerPrefs(),
    );

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Démarrer'),
    );

    expect(bouton.onPressed, isNull);
  });

  testWidgets('annule un nouveau joueur', (WidgetTester tester) async {
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, joueurs, creerMatchs(creerResultat()), creerPrefs());

    await tester.tap(find.text('Nouveau joueur'));
    await tester.pumpAndSettle();

    expect(find.text('Nouveau joueur'), findsNWidgets(2));

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => joueurs.ajouter(any()));
  });

  testWidgets('ajoute un joueur en equipe 2', (WidgetTester tester) async {
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, joueurs, creerMatchs(creerResultat()), creerPrefs());

    await tester.tap(find.text('Nouveau joueur'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    verify(() => joueurs.ajouter('Ana')).called(1);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('ajoute un joueur en equipe 1 sans pseudo', (
    WidgetTester tester,
  ) async {
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(
      tester,
      joueurs,
      creerMatchs(creerResultat()),
      creerPrefs(pseudo: ''),
    );

    await tester.tap(find.text('Nouveau joueur'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('change le sport', (WidgetTester tester) async {
    await afficher(
      tester,
      creerJoueurs(),
      creerMatchs(creerResultat()),
      creerPrefs(),
    );

    final String autre = Sport.listTousSports[1].nom;

    await tester.tap(find.byType(DropdownButtonFormField<Sport>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(autre).last);
    await tester.pumpAndSettle();

    expect(find.text(autre), findsOneWidget);
  });

  testWidgets('change l equipe 1', (WidgetTester tester) async {
    await afficher(
      tester,
      creerJoueurs(),
      creerMatchs(creerResultat()),
      creerPrefs(),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lina').last);
    await tester.pumpAndSettle();

    expect(find.text('Lina'), findsOneWidget);
  });

  testWidgets('demarre un match et l enregistre', (WidgetTester tester) async {
    final EnregistrementMatch resultat = creerResultat();
    final MockJoueursProvider joueurs = creerJoueurs();
    final MockMatchsProvider matchs = creerMatchs(resultat);
    await afficher(tester, joueurs, matchs, creerPrefs());

    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lina').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Démarrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PageMatch), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop(resultat);
    await tester.pumpAndSettle();

    verify(() => matchs.ajouter(resultat)).called(1);
    expect(find.text('Match enregistré : 6 - 2'), findsOneWidget);
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 3),
    );
  });

  testWidgets('annule le match enregistre', (WidgetTester tester) async {
    final EnregistrementMatch resultat = creerResultat();
    final MockMatchsProvider matchs = creerMatchs(resultat);
    await afficher(tester, creerJoueurs(), matchs, creerPrefs());

    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lina').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Démarrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop(resultat);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verify(() => matchs.supprimerUn(1)).called(1);
  });

  testWidgets('prend le sport enregistre', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = MockPreferencesProvider();
    when(() => prefs.pseudo).thenReturn('Yanis');
    when(() => prefs.sport).thenReturn(Sport.listTousSports[2].id);
    when(() => prefs.charger()).thenAnswer((_) async {});

    await afficher(tester, creerJoueurs(), creerMatchs(creerResultat()), prefs);

    expect(find.text(Sport.listTousSports[2].nom), findsOneWidget);
  });
}
