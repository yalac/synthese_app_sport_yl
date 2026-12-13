import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/widgets/carte_match.dart';

void main() {
  final EnregistrementMatch match = EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: 6,
    scoreEquipe2: 3,
    date: DateTime(2026, 1, 1),
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Lina', equipe: 2),
    ],
  );

  testWidgets('carteMatch affiche le score, le sport et la date', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: CarteMatch(match: match)));
    expect(find.text('Yanis 6 - 3 Lina'), findsOneWidget);
    expect(
      find.textContaining('${Sport.listTousSports.first.nom} - 01/01/2026'),
      findsOneWidget,
    );
  });

  testWidgets('sans onSupprimer il n\'y a pas de corbeille', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: CarteMatch(match: match)));
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('la corbeille et l\'ouverture appellent les callback', (
    WidgetTester tester,
  ) async {
    int suppressions = 0;
    int ouvertures = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: CarteMatch(
          match: match,
          onSupprimer: () => suppressions++,
          onOuvrir: () => ouvertures++,
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    expect(suppressions, 1);

    await tester.tap(find.byType(ListTile));
    await tester.pump();
    expect(ouvertures, 1);
  });

  testWidgets('le commantaire est affiche', (WidgetTester tester) async {
    final EnregistrementMatch avecCommentaire = match.copyWith(
      commentaire: 'Beau match',
    );
    await tester.pumpWidget(
      MaterialApp(home: CarteMatch(match: avecCommentaire)),
    );
    expect(find.text('Beau match'), findsOneWidget);
  });
}
