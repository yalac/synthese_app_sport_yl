import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_match.dart';
import 'package:synthese_app_sport_yl/widgets/equipe.dart';

ConfigurationMatch creerConfig() {
  return ConfigurationMatch(
    sport: Sport.listTousSports.first,
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
    ],
  );
}

late EnregistrementMatch? resultat;

Future<void> afficher(WidgetTester tester) async {
  resultat = null;

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) => ElevatedButton(
          onPressed: () async {
            resultat = await Navigator.push<EnregistrementMatch>(
              context,
              MaterialPageRoute<EnregistrementMatch>(
                builder: (BuildContext context) =>
                    PageMatch(config: creerConfig()),
              ),
            );
          },
          child: Text('ouvrir'),
        ),
      ),
    ),
  );

  await tester.tap(find.text('ouvrir'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void ajouterPoints(WidgetTester tester, bool equipeUne, int nombre) {
  final Equipe equipe = tester.widget<Equipe>(
    equipeUne ? find.byType(Equipe).first : find.byType(Equipe).last,
  );
  for (int i = 0; i < nombre; i++) {
    equipe.plus();
  }
}

void ajouterPointsDesDeux(WidgetTester tester, int nombre) {
  for (int i = 0; i < nombre; i++) {
    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    tester.widget<Equipe>(find.byType(Equipe).last).plus();
  }
}

void main() {
  final int cible = Sport.listTousSports.first.pointsPourGagner;

  testWidgets('affiche le sport et les equipes', (WidgetTester tester) async {
    await afficher(tester);

    expect(find.text(Sport.listTousSports.first.nom), findsOneWidget);
    expect(find.byType(Equipe), findsNWidgets(2));
    expect(find.text('Sets : 0 - 0'), findsOneWidget);
    expect(find.text('Valider le set'), findsOneWidget);
  });

  testWidgets('affiche la regle du sport', (WidgetTester tester) async {
    await afficher(tester);

    expect(
      find.text('Set en $cible points, 2 points d\'écart - 2 sets gagnants'),
      findsOneWidget,
    );
  });

  testWidgets('ajoute et retire des points', (WidgetTester tester) async {
    await afficher(tester);

    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    await tester.pump();

    expect(tester.widget<Equipe>(find.byType(Equipe).first).score, 2);

    tester.widget<Equipe>(find.byType(Equipe).first).moins();
    tester.widget<Equipe>(find.byType(Equipe).last).plus();
    tester.widget<Equipe>(find.byType(Equipe).last).moins();
    await tester.pump();

    expect(tester.widget<Equipe>(find.byType(Equipe).first).score, 1);
    expect(tester.widget<Equipe>(find.byType(Equipe).last).score, 0);
  });

  testWidgets('refuse un score negatif', (WidgetTester tester) async {
    await afficher(tester);

    for (int i = 0; i < 3; i++) {
      tester.widget<Equipe>(find.byType(Equipe).first).moins();
    }
    await tester.pump();

    expect(tester.widget<Equipe>(find.byType(Equipe).first).score, 0);
    expect(find.text('Sets : 0 - 0'), findsOneWidget);
  });

  testWidgets('desactive le bouton sous la cible', (WidgetTester tester) async {
    await afficher(tester);

    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    await tester.pump();

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Valider le set'),
    );

    expect(bouton.onPressed, isNull);
  });

  testWidgets('desactive le bouton a egalite', (WidgetTester tester) async {
    await afficher(tester);

    ajouterPointsDesDeux(tester, cible);
    await tester.pump();

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Valider le set'),
    );

    expect(bouton.onPressed, isNull);
  });

  testWidgets('desactive le bouton sans deux points d ecart', (
    WidgetTester tester,
  ) async {
    await afficher(tester);

    ajouterPointsDesDeux(tester, cible - 1);
    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    await tester.pump();

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Valider le set'),
    );

    expect(bouton.onPressed, isNull);
  });

  testWidgets('valide un set', (WidgetTester tester) async {
    await afficher(tester);

    ajouterPoints(tester, true, cible);
    await tester.pump();
    await tester.tap(find.text('Valider le set'));
    await tester.pump();

    expect(find.text('Sets : 1 - 0'), findsOneWidget);
    expect(find.text('$cible-0'), findsOneWidget);
    expect(tester.widget<Equipe>(find.byType(Equipe).first).score, 0);
  });

  testWidgets('bloque les points quand le set est gagne', (
    WidgetTester tester,
  ) async {
    await afficher(tester);

    ajouterPoints(tester, true, cible);
    await tester.pump();

    tester.widget<Equipe>(find.byType(Equipe).first).plus();
    await tester.pump();

    expect(tester.widget<Equipe>(find.byType(Equipe).first).score, cible);
  });

  testWidgets('grise le bouton quand le set est gagne', (
    WidgetTester tester,
  ) async {
    await afficher(tester);

    ajouterPoints(tester, true, cible);
    await tester.pump();

    final ElevatedButton bouton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '+1').first,
    );

    expect(bouton.onPressed, isNull);
  });

  testWidgets('termine le match au dernier set', (WidgetTester tester) async {
    await afficher(tester);

    final int pourGagner = Sport.listTousSports.first.setsPourGagner;

    for (int i = 0; i < pourGagner; i++) {
      tester.widget<Equipe>(find.byType(Equipe).first).plus();
      for (int point = 1; point < cible; point++) {
        tester.widget<Equipe>(find.byType(Equipe).first).plus();
      }
      await tester.pump();
      await tester.tap(find.text('Valider le set'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tester.pump(const Duration(seconds: 1));

    expect(resultat, isNotNull);
    expect(resultat!.scoreEquipe1, pourGagner);
    expect(resultat!.scoreEquipe2, 0);
    expect(resultat!.sets.length, pourGagner);
    expect(find.byType(PageMatch), findsNothing);
  });
}
