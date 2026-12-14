import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/pages/page_liste_joueurs.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_database_service.dart';

void main() {
  late MockDatabaseService base;

  setUp(() {
    base = MockDatabaseService();
    setupTestLocator(baseDonnees: base);
    when(() => base.lireMatchs())
        .thenAnswer((_) async => <EnregistrementMatch>[]);
    when(() => base.lireNomsCatalogue()).thenAnswer((_) async => ['Yanis']);
  });

  Widget enveloppe() {
    return ChangeNotifierProvider<MatchsProvider>(
      create: (_) => MatchsProvider(),
      child: MaterialApp(home: PageListeJoueurs()),
    );
  }

  testWidgets('affiche le joueur du catalogue', (WidgetTester tester) async {
    await tester.pumpWidget(enveloppe());
    await tester.pumpAndSettle();

    expect(find.text('Yanis'), findsOneWidget);
  });

  testWidgets('affiche un message si la recherche est vide', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(enveloppe());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(SearchBar), 'zzz');
    await tester.pumpAndSettle();

    expect(
      find.text('Aucun joueur ne correspond à ta recherche'),
      findsOneWidget,
    );
  });
}
