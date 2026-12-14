import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_parametres.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class MockPreferencesProvider extends Mock implements PreferencesProvider {}

class MockMatchsProvider extends Mock implements MatchsProvider {}

class MockJoueursProvider extends Mock implements JoueursProvider {}

MockPreferencesProvider creerPrefs({
  String pseudo = 'Yanis',
  String theme = 'clair',
}) {
  final MockPreferencesProvider prefs = MockPreferencesProvider();
  when(() => prefs.pseudo).thenReturn(pseudo);
  when(() => prefs.sport).thenReturn(Sport.listTousSports.first.id);
  when(() => prefs.theme).thenReturn(theme);
  when(() => prefs.setPseudo(any())).thenAnswer((_) async {});
  when(() => prefs.setSport(any())).thenAnswer((_) async {});
  when(() => prefs.setTheme(any())).thenAnswer((_) async {});
  when(() => prefs.charger()).thenAnswer((_) async {});
  return prefs;
}

MockMatchsProvider creerMatchs() {
  final MockMatchsProvider matchs = MockMatchsProvider();
  when(() => matchs.supprimerTous()).thenAnswer((_) async {});
  return matchs;
}

MockJoueursProvider creerJoueurs() {
  final MockJoueursProvider joueurs = MockJoueursProvider();
  when(() => joueurs.supprimerTous()).thenAnswer((_) async {});
  when(() => joueurs.supprimer(any())).thenAnswer((_) async {});
  when(() => joueurs.ajouter(any())).thenAnswer((_) async {});
  return joueurs;
}

Future<void> afficher(
  WidgetTester tester,
  MockPreferencesProvider prefs,
  MockMatchsProvider matchs, [
  MockJoueursProvider? joueurs,
]) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<PreferencesProvider>.value(value: prefs),
        ChangeNotifierProvider<MatchsProvider>.value(value: matchs),
        ChangeNotifierProvider<JoueursProvider>.value(
          value: joueurs ?? creerJoueurs(),
        ),
      ],
      child: MaterialApp(home: PageParametres()),
    ),
  );
  await tester.pumpAndSettle();
}

/// Fait defiler jusqu'au texte, puis le touche.
Future<void> toucher(WidgetTester tester, String texte) async {
  await tester.ensureVisible(find.text(texte));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texte));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('affiche les valeurs enregistrees', (WidgetTester tester) async {
    await afficher(tester, creerPrefs(), creerMatchs());

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Yanis'), findsOneWidget);
    expect(find.text('Thème clair'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
    expect(find.text('Zone dangereuse'), findsOneWidget);
  });

  testWidgets('enregistre le pseudo et le sport', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    await afficher(tester, prefs, creerMatchs());

    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, prefs, creerMatchs(), joueurs);

    await tester.enterText(find.byType(TextField), 'Yanis2');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    verify(() => prefs.setPseudo('Yanis2')).called(1);
    verify(() => prefs.setSport(Sport.listTousSports.first.id)).called(1);
    verify(() => joueurs.supprimer('Yanis')).called(1);
    verify(() => joueurs.ajouter('Yanis2')).called(1);
    expect(find.text('Préférences enregistrées'), findsOneWidget);
  });

  testWidgets('change le sport', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    await afficher(tester, prefs, creerMatchs());

    final String deuxieme = Sport.listTousSports[1].nom;
    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(deuxieme).last);
    await tester.pumpAndSettle();

    expect(find.text(deuxieme), findsOneWidget);
  });

  testWidgets('change le theme', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    await afficher(tester, prefs, creerMatchs());

    await tester.tap(find.byType(DropdownButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thème sombre').last);
    await tester.pumpAndSettle();

    expect(find.text('Thème sombre'), findsOneWidget);
    verify(() => prefs.setTheme('sombre')).called(1);
  });

  testWidgets('annule la suppression des matchs', (WidgetTester tester) async {
    final MockMatchsProvider matchs = creerMatchs();
    await afficher(tester, creerPrefs(), matchs);

    await toucher(tester, 'Supprimer tous les matchs');

    expect(find.text('Supprimer tous les matchs ?'), findsOneWidget);
    expect(
      find.textContaining('La liste des joueurs est conservée'),
      findsOneWidget,
    );

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => matchs.supprimerTous());
  });

  testWidgets('confirme la suppression des matchs', (
    WidgetTester tester,
  ) async {
    final MockMatchsProvider matchs = creerMatchs();
    await afficher(tester, creerPrefs(), matchs);

    await toucher(tester, 'Supprimer tous les matchs');
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    verify(() => matchs.supprimerTous()).called(1);
    expect(find.text('Matchs supprimés'), findsOneWidget);
  });

  testWidgets('annule le vidage des joueurs', (WidgetTester tester) async {
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, creerPrefs(), creerMatchs(), joueurs);

    await toucher(tester, 'Vider la liste des joueurs');

    expect(find.text('Vider la liste des joueurs ?'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => joueurs.supprimerTous());
  });

  testWidgets('vide la liste des joueurs', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, prefs, creerMatchs(), joueurs);

    await toucher(tester, 'Vider la liste des joueurs');
    await tester.tap(find.text('Vider'));
    await tester.pumpAndSettle();

    verify(() => joueurs.supprimerTous()).called(1);
    expect(find.textContaining('Liste des joueurs vidée'), findsOneWidget);
  });

  testWidgets('efface le nom', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, prefs, creerMatchs(), joueurs);

    await toucher(tester, 'Effacer mon nom');

    expect(find.text('Effacer ton nom ?'), findsOneWidget);
    await tester.tap(find.text('Effacer'));
    await tester.pumpAndSettle();

    verify(() => prefs.setPseudo('')).called(1);
    verify(() => joueurs.supprimer('Yanis')).called(1);
    expect(find.textContaining('Nom effacé'), findsOneWidget);
  });

  testWidgets('annule l effacement du nom', (WidgetTester tester) async {
    final MockPreferencesProvider prefs = creerPrefs();
    final MockJoueursProvider joueurs = creerJoueurs();
    await afficher(tester, prefs, creerMatchs(), joueurs);

    await toucher(tester, 'Effacer mon nom');
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => prefs.setPseudo(''));
    verifyNever(() => joueurs.supprimer('Yanis'));
  });

  testWidgets('affiche le pseudo charge apres coup', (
    WidgetTester tester,
  ) async {
    String pseudo = '';
    final MockPreferencesProvider prefs = creerPrefs(pseudo: '');
    when(() => prefs.pseudo).thenAnswer((_) => pseudo);

    await afficher(tester, prefs, creerMatchs());
    expect(find.text('Yanis'), findsNothing);

    pseudo = 'Yanis';
    await afficher(tester, prefs, creerMatchs());

    expect(find.text('Yanis'), findsOneWidget);
  });
}
