import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_principale.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class MockJoueursProvider extends Mock implements JoueursProvider {}

class MockMatchsProvider extends Mock implements MatchsProvider {}

class MockPreferencesProvider extends Mock implements PreferencesProvider {}

MockPreferencesProvider creerPrefs({String pseudo = 'Yanis'}) {
  final MockPreferencesProvider prefs = MockPreferencesProvider();
  when(() => prefs.pseudo).thenReturn(pseudo);
  when(() => prefs.sport).thenReturn(Sport.listTousSports.first.id);
  when(() => prefs.theme).thenReturn('clair');
  when(() => prefs.charger()).thenAnswer((_) async {});
  when(() => prefs.setPseudo(any())).thenAnswer((_) async {});
  when(() => prefs.setSport(any())).thenAnswer((_) async {});
  when(() => prefs.setTheme(any())).thenAnswer((_) async {});
  return prefs;
}

MockJoueursProvider creerJoueurs() {
  final MockJoueursProvider joueurs = MockJoueursProvider();
  when(() => joueurs.joueurs).thenAnswer((_) async => <String>[]);
  when(() => joueurs.ajouter(any())).thenAnswer((_) async {});
  return joueurs;
}

MockMatchsProvider creerMatchs() {
  final MockMatchsProvider matchs = MockMatchsProvider();
  when(() => matchs.matchs).thenAnswer((_) async => <EnregistrementMatch>[]);
  when(() => matchs.catalogue).thenAnswer((_) async => <String>[]);
  when(() => matchs.charger()).thenAnswer((_) async {});
  when(() => matchs.rechargerCatalogue()).thenAnswer((_) async {});
  return matchs;
}

Future<void> afficher(
  WidgetTester tester,
  MockPreferencesProvider prefs,
  MockJoueursProvider joueurs,
  MockMatchsProvider matchs,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<PreferencesProvider>.value(value: prefs),
        ChangeNotifierProvider<JoueursProvider>.value(value: joueurs),
        ChangeNotifierProvider<MatchsProvider>.value(value: matchs),
      ],
      child: MaterialApp(home: PagePrincipale()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('affiche les six onglets', (WidgetTester tester) async {
    await afficher(tester, creerPrefs(), creerJoueurs(), creerMatchs());

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    final Finder onglets = find.byType(BottomNavigationBar);

    expect(
      find.descendant(of: onglets, matching: find.text('Accueil')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: onglets, matching: find.text('Nouveau')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: onglets, matching: find.text('Historique')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: onglets, matching: find.text('Joueurs')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: onglets, matching: find.text('Paramètres')),
      findsOneWidget,
    );
    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack).first).index,
      0,
    );
  });

  testWidgets('change l\'onglet affiche', (WidgetTester tester) async {
    await afficher(tester, creerPrefs(), creerJoueurs(), creerMatchs());

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Paramètres'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack).first).index,
      5,
    );
  });

  testWidgets('demande le nom au premier lancement', (
    WidgetTester tester,
  ) async {
    final MockPreferencesProvider prefs = creerPrefs(pseudo: '');
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, prefs, joueurs, creerMatchs());

    expect(find.text('Bienvenue'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Yanis',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Enregistrer'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => prefs.setPseudo('Yanis')).called(1);
    verify(() => joueurs.ajouter('Yanis')).called(1);
    expect(find.text('Bienvenue'), findsNothing);
  });

  testWidgets('ignore un nom vide', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs(pseudo: '');
    await afficher(tester, prefs, creerJoueurs(), creerMatchs());

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Enregistrer'),
      ),
    );
    await tester.pumpAndSettle();

    verifyNever(() => prefs.setPseudo(any()));
    expect(find.text('Bienvenue'), findsNothing);
  });

  testWidgets('reporte la saisie du nom', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs(pseudo: '');
    await afficher(tester, prefs, creerJoueurs(), creerMatchs());

    expect(find.text('Bienvenue'), findsOneWidget);

    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();

    verifyNever(() => prefs.setPseudo(any()));
    expect(find.text('Bienvenue'), findsNothing);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });
}
