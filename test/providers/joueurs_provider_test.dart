import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_database_service.dart';

void main() {
  late MockDatabaseService base;

  setUp(() {
    base = MockDatabaseService();
    setupTestLocator(baseDonnees: base);
    when(() => base.lireNomsCatalogue()).thenAnswer((_) async => ['Yanis']);
  });

  test('la liste est lue une seule fois', () async {
    when(() => base.lireJoueurs()).thenAnswer((_) async => ['Yanis']);
    final JoueursProvider provider = JoueursProvider();
    expect(await provider.joueurs, ['Yanis']);
    await provider.joueurs;
    verify(() => base.lireJoueurs()).called(1);
  });

  test('ajouter enregistre le nom puis notifie', () async {
    when(() => base.lireJoueurs()).thenAnswer((_) async => ['Yanis']);
    when(() => base.ajouterJoueur(any())).thenAnswer((_) async {});

    final JoueursProvider provider = JoueursProvider();
    bool notifie = false;
    provider.addListener(() => notifie = true);

    await provider.ajouter('Lina');
    verify(() => base.ajouterJoueur('Lina')).called(1);
    expect(notifie, isTrue);
  });

  test('ajouter vide le cache du catalogue', () async {
    when(() => base.lireJoueurs()).thenAnswer((_) async => ['Yanis']);
    when(() => base.ajouterJoueur(any())).thenAnswer((_) async {});

    final MatchsProvider matchs = MatchsProvider();
    await matchs.catalogue;

    final JoueursProvider provider = JoueursProvider();
    await provider.ajouter('Lina');
    await matchs.catalogue;

    verify(() => base.lireNomsCatalogue()).called(2);
  });

  test('supprimerTous vide le catalogue et notifie', () async {
    when(() => base.lireJoueurs()).thenAnswer((_) async => <String>[]);
    when(() => base.supprimerTousLesJoueurs()).thenAnswer((_) async {});

    final MatchsProvider matchs = MatchsProvider();
    await matchs.catalogue;

    final JoueursProvider provider = JoueursProvider();
    bool notifie = false;
    provider.addListener(() => notifie = true);

    await provider.supprimerTous();

    verify(() => base.supprimerTousLesJoueurs()).called(1);
    await matchs.catalogue;
    verify(() => base.lireNomsCatalogue()).called(2);
    expect(notifie, isTrue);
  });

  test('supprimer efface un nom du catalogue', () async {
    when(() => base.supprimerJoueur(any())).thenAnswer((_) async {});
    when(() => base.lireJoueurs()).thenAnswer((_) async => <String>[]);

    final JoueursProvider provider = JoueursProvider();

    await provider.supprimer('Yanis');

    verify(() => base.supprimerJoueur('Yanis')).called(1);
  });
}
