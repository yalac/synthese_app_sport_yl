import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_accueil.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_database_service.dart';

void main() {
  late MockDatabaseService base;

  EnregistrementMatch creerMatch(DateTime date) {
    return EnregistrementMatch(
      sport: Sport.tennis,
      scoreEquipe1: 6,
      scoreEquipe2: 3,
      date: date,
    );
  }

  Widget envelopper(ValueChanged<int> onOnglet) {
    return ChangeNotifierProvider<MatchsProvider>(
      create: (_) => MatchsProvider(),
      child: MaterialApp(home: PageAccueil(onOnglet: onOnglet)),
    );
  }

  setUp(() {
    base = MockDatabaseService();
    setupTestLocator(baseDonnees: base);
  });

  testWidgets('affiche le chargement', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) => Completer<List<EnregistrementMatch>>().future);
    await tester.pumpWidget(envelopper((_) {}));
    expect(find.text('Chargement...'), findsOneWidget);
  });

  testWidgets('affiche l\'erreur', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) async => throw Exception('ko'));

    await tester.pumpWidget(envelopper((_) {}));
    await tester.pump();
    expect(find.text('Résumé indisponible'), findsOneWidget);
  });

  testWidgets('affiche l\'etat vide', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer((_) async => []);

    await tester.pumpWidget(envelopper((_) {}));
    await tester.pump();

    expect(find.text('Aucun match enregistré'), findsOneWidget);
    expect(find.text('Commence par créer un match'), findsOneWidget);
  });

  testWidgets('affiche un seul match', (WidgetTester tester) async {
    when(() => base.lireMatchs())
        .thenAnswer((_) async => [creerMatch(DateTime(2026, 1, 10))]);

    await tester.pumpWidget(envelopper((_) {}));
    await tester.pump();

    expect(find.text('1 match enregistré'), findsOneWidget);
    expect(find.textContaining('Dernier'), findsOneWidget);
    expect(find.textContaining('10/01/2026'), findsOneWidget);
  });

  testWidgets('affiche le dernier match et le nombre', (
    WidgetTester tester,
  ) async {
    when(() => base.lireMatchs()).thenAnswer(
      (_) async => [
        creerMatch(DateTime(2026, 1, 5)),
        creerMatch(DateTime(2026, 3, 5)),
        creerMatch(DateTime(2026, 2, 1)),
      ],
    );

    await tester.pumpWidget(envelopper((_) {}));
    await tester.pump();

    expect(find.text('3 match enregistrés'), findsOneWidget);
    expect(find.textContaining('Dernier'), findsOneWidget);
    expect(find.textContaining('05/03/2026'), findsOneWidget);
  });

  testWidgets('les boutons changent d\'onglet', (WidgetTester tester) async {
    when(() => base.lireMatchs()).thenAnswer((_) async => []);

    final List<int> onglets = <int>[];
    await tester.pumpWidget(envelopper(onglets.add));
    await tester.pump();

    for (final String libelle in <String>[
      'Nouveau match',
      'Historique',
      'Classement',
      'Joueurs',
    ]) {
      await tester.ensureVisible(find.text(libelle));
      await tester.tap(find.text(libelle));
      await tester.pump();
    }
    expect(onglets, <int>[1, 2, 3, 4]);
  });
}
