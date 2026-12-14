import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_database_service.dart';
import '../widgets/bouton_modifier_score_test.dart';

void main() {
  late MockDatabaseService base;

  final EnregistrementMatch match = EnregistrementMatch(
    sport: Sport.listTousSports.first,
    scoreEquipe1: 6,
    scoreEquipe2: 3,
    date: DateTime(2026, 1, 1),
  );

  setUp(() {
    base = MockDatabaseService();
    setupTestLocator(baseDonnees: base);
  });

  group('MatchsProvider', () {
    test('le succes rend la lsite', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      final MatchsProvider provider = MatchsProvider();
      expect(await provider.matchs, hasLength(1));
    });

    test('l\'erreur remonte l\'exception', () async {
      when(() => base.lireMatchs())
          .thenAnswer((_) async => throw Exception('base indisponible'));
      final MatchsProvider provider = MatchsProvider();
      await expectLater(provider.matchs, throwsException);
    });

    test('la liste est lue une seule fois', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      final MatchsProvider provider = MatchsProvider();
      await provider.matchs;
      await provider.matchs;
      verify(() => base.lireMatchs()).called(1);
    });

    test('charger vide le cache et notifie', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      final MatchsProvider provider = MatchsProvider();
      await provider.matchs;

      bool notifie = false;
      provider.addListener(() => notifie = true);

      provider.charger();
      await provider.matchs;

      expect(notifie, isTrue);
      verify(() => base.lireMatchs()).called(2);
    });

    test('ajoute enregistre puis notifoe', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      when(() => base.ajouterMatch(any())).thenAnswer((_) async => 1);
      final MatchsProvider provider = MatchsProvider();

      bool notifie = false;
      provider.addListener(() => notifie = true);

      await provider.ajouter(match);
      verify(() => base.ajouterMatch(match)).called(1);
      expect(notifie, isTrue);
    });

    test('recharger relit la liste et notifie', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);

      final MatchsProvider provider = MatchsProvider();
      await provider.matchs;

      bool notifie = false;
      provider.addListener(() => notifie = true);

      await provider.recharger();
      expect(notifie, isTrue);
      verify(() => base.lireMatchs()).called(2);
    });

    test('supprimerUn supprime puis notifie', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => []);
      when(() => base.supprimerUnMatch(any())).thenAnswer((_) async {});

      final MatchsProvider provider = MatchsProvider();
      bool notifie = false;
      provider.addListener(() => notifie = true);

      await provider.supprimerUn(1);
      verify(() => base.supprimerUnMatch(1)).called(1);
      expect(notifie, isTrue);
    });

    test('supprimerTous vide la base puis notifie', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => []);
      when(() => base.supprimerTousLesMatchs()).thenAnswer((_) async {});

      final MatchsProvider provider = MatchsProvider();
      bool notifie = false;
      provider.addListener(() => notifie = true);

      await provider.supprimerTous();
      verify(() => base.supprimerTousLesMatchs()).called(1);
      expect(notifie, isTrue);
    });

    test('modifierMatch enregistre puis relit la base', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      when(() => base.modifierMatch(any())).thenAnswer((_) async {});

      final MatchsProvider provider = MatchsProvider();
      await provider.matchs;
      bool notifie = false;
      provider.addListener(() => notifie = true);
      await provider.modifierMatch(match);

      verify(() => base.modifierMatch(match)).called(1);
      verify(() => base.lireMatchs()).called(2);
      expect(notifie, isTrue);
    });

    test('le catalogue est lu une seule fois', () async {
      when(() => base.lireNomsCatalogue()).thenAnswer((_) async => ['Yanis']);

      final MatchsProvider provider = MatchsProvider();
      expect(await provider.catalogue, ['Yanis']);

      await provider.catalogue;
      verify(() => base.lireNomsCatalogue()).called(1);
    });

    test('rechargerCatalogue vide le cache et notifie', () async {
      when(() => base.lireNomsCatalogue()).thenAnswer((_) async => ['Yanis']);

      final MatchsProvider provider = MatchsProvider();
      await provider.catalogue;
      bool notifie = false;
      provider.addListener(() => notifie = true);
      provider.rechargerCatalogue();

      await provider.catalogue;
      expect(notifie, isTrue);
      verify(() => base.lireNomsCatalogue()).called(2);
    });

    test('ajouter vide aussi le cache du catalogue', () async {
      when(() => base.lireMatchs()).thenAnswer((_) async => [match]);
      when(() => base.lireNomsCatalogue()).thenAnswer((_) async => ['Yanis']);
      when(() => base.ajouterMatch(any())).thenAnswer((_) async => 1);
      when(() => base.lireMatchs())
          .thenAnswer((_) async => <EnregistrementMatch>[]);

      final MatchsProvider provider = MatchsProvider();
      await provider.catalogue;
      await provider.ajouter(match);
      await provider.catalogue;

      verify(() => base.lireNomsCatalogue()).called(2);
    });

    test('ajouter retourne l id du match', () async {
      when(() => base.ajouterMatch(any())).thenAnswer((_) async => 7);
      when(() => base.lireMatchs())
          .thenAnswer((_) async => <EnregistrementMatch>[]);
      when(() => base.lireNomsCatalogue()).thenAnswer((_) async => <String>[]);

      final MatchsProvider provider = MatchsProvider();

      final int id = await provider.ajouter(creerMatch());

      expect(id, 7);
    });
  });
}
