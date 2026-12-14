import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

import '../helpers/setup_test_locator.dart';
import '../mocks/mock_preferences_service.dart';

void main() {
  late MockPreferencesService service;

  setUp(() {
    service = MockPreferencesService();

    when(() => service.lirePseudo()).thenAnswer((_) async => null);
    when(() => service.lireSport()).thenAnswer((_) async => null);
    when(() => service.lireTheme()).thenAnswer((_) async => null);
    when(() => service.ecrirePseudo(any())).thenAnswer((_) async {});
    when(() => service.ecrireSport(any())).thenAnswer((_) async {});
    when(() => service.ecrireTheme(any())).thenAnswer((_) async {});

    setupTestLocator(preferences: service);
  });

  test('valeurs par défaut sans préférence enregistré', () async {
    final PreferencesProvider provider = PreferencesProvider();
    await provider.charger();

    expect(provider.pseudo, '');
    expect(provider.sport, Sport.badminton.id);
    expect(provider.theme, 'systeme');
    expect(provider.modeTheme, ThemeMode.system);
  });

  test('charger relit les valeurs enregistrées', () async {
    when(() => service.lirePseudo()).thenAnswer((_) async => 'Yanis');
    when(() => service.lireTheme()).thenAnswer((_) async => 'sombre');

    final PreferencesProvider provider = PreferencesProvider();
    await provider.charger();

    expect(provider.pseudo, 'Yanis');
    expect(provider.theme, 'sombre');
    expect(provider.modeTheme, ThemeMode.dark);
  });

  test('setPseudo enregistre et notifie', () async {
    final PreferencesProvider provider = PreferencesProvider();
    await provider.charger();

    bool notifie = false;
    provider.addListener(() => notifie = true);
    await provider.setPseudo('Lina');

    expect(provider.pseudo, 'Lina');
    expect(notifie, isTrue);
    verify(() => service.ecrirePseudo('Lina')).called(1);
  });

  test('setTheme change le mode et enregistre', () async {
    final PreferencesProvider provider = PreferencesProvider();
    await provider.charger();

    await provider.setTheme('clair');
    expect(provider.modeTheme, ThemeMode.light);

    await provider.setTheme('sombre');
    expect(provider.modeTheme, ThemeMode.dark);

    verify(() => service.ecrireTheme('sombre')).called(1);
  });

  test('setSport enregistre et notifie', () async {
    final PreferencesProvider provider = PreferencesProvider();
    await provider.charger();
    bool notifie = false;
    provider.addListener(() => notifie = true);

    await provider.setSport(Sport.tennis.id);
    expect(provider.sport, Sport.tennis.id);
    expect(notifie, true);
    verify(() => service.ecrireSport(Sport.tennis.id)).called(1);
  });

  test('charger ne lit qu une seule fois', () async {
    final PreferencesProvider provider = PreferencesProvider();

    await provider.charger();
    await provider.charger();

    verify(() => service.lirePseudo()).called(1);
    verify(() => service.lireSport()).called(1);
    verify(() => service.lireTheme()).called(1);
  });
}
