import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_detail_match.dart';
import 'package:synthese_app_sport_yl/utils/format.dart';
import 'package:synthese_app_sport_yl/widgets/bouton_modifier_score.dart';
import 'package:synthese_app_sport_yl/widgets/champ_commentaire.dart';

EnregistrementMatch creerMatch({
  int scoreEquipe1 = 6,
  int scoreEquipe2 = 2,
  int duree = 0,
}) {
  return EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: scoreEquipe1,
    scoreEquipe2: scoreEquipe2,
    date: DateTime(2026, 1, 10),
    duree: duree,
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
      Joueur(nom: 'Ana', equipe: 3),
    ],
  );
}

Future<void> afficher(WidgetTester tester, EnregistrementMatch match) async {
  await tester.pumpWidget(MaterialApp(home: PageDetailMatch(match: match)));
}

void main() {
  testWidgets('affiche le sport, la date et les scores', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    expect(find.textContaining('Détail'), findsOneWidget);
    expect(
      find.text('${Sport.listTousSports.first.nom} - 10/01/2026'),
      findsOneWidget,
    );
    expect(find.text('6 - 2'), findsOneWidget);
    expect(find.text('Yanis'), findsNWidgets(3));
    expect(find.text('Lina'), findsNWidgets(3));
  });

  testWidgets('affiche le vainqueur de chaque equipe', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    expect(find.text('Yanis remporte le match'), findsOneWidget);

    await tester.pumpWidget(SizedBox.shrink());
    await afficher(tester, creerMatch(scoreEquipe1: 2, scoreEquipe2: 6));
    expect(find.text('Lina remporte le match'), findsOneWidget);
  });

  testWidgets('affiche la duree seulement si elle existe', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    expect(find.textContaining('Durée'), findsNothing);

    await tester.pumpWidget(SizedBox.shrink());
    await afficher(tester, creerMatch(duree: 3600));
    expect(find.text('Durée : ${formaterDuree(3600)}'), findsOneWidget);
  });

  testWidgets('affiche les joueurs de chaque equipe', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    expect(find.text('Yanis'), findsNWidgets(3));
    expect(find.text('Lina'), findsNWidgets(3));
    expect(find.text('Ana'), findsNothing);
  });

  testWidgets('affiche le bouton de score et le commentaire', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    expect(find.byType(BoutonModifierScore), findsOneWidget);
    expect(find.byType(ChampCommentaire), findsOneWidget);
  });

  testWidgets('un nouveau score met la page a jour', (
    WidgetTester tester,
  ) async {
    await afficher(tester, creerMatch());
    final BoutonModifierScore bouton = tester.widget<BoutonModifierScore>(
      find.byType(BoutonModifierScore),
    );
    bouton.onModifie(creerMatch(scoreEquipe1: 7));
    await tester.pump();
    expect(find.text('7 - 2'), findsOneWidget);
  });

  testWidgets('affiche les sets', (WidgetTester tester) async {
    final EnregistrementMatch match = EnregistrementMatch(
      sport: Sport.listTousSports.first,
      scoreEquipe1: 2,
      scoreEquipe2: 0,
      date: DateTime(2026, 1, 10),
      joueurs: [
        Joueur(nom: 'Yanis', equipe: 1),
        Joueur(nom: 'Lina', equipe: 2),
      ],
      sets: [ScoreSet(score1: 6, score2: 4), ScoreSet(score1: 6, score2: 2)],
    );

    await afficher(tester, match);
    expect(find.text('Sets : ${match.setsAfficher}'), findsOneWidget);
  });
}
