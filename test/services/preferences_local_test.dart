import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synthese_app_sport_yl/services/preferences_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('les valeurs valent null au depart', () async {
    final PreferencesLocal prefs = PreferencesLocal();
    expect(await prefs.lirePseudo(), isNull);
    expect(await prefs.lireSport(), isNull);
    expect(await prefs.lireTheme(), isNull);
  });

  test('pseudo enregistre puis relu', () async {
    final PreferencesLocal prefs = PreferencesLocal();
    await prefs.ecrirePseudo('Yanis');
    expect(await prefs.lirePseudo(), 'Yanis');
  });

  test('sport enregistre puis relu', () async {
    final PreferencesLocal prefs = PreferencesLocal();
    await prefs.ecrireSport('tennis');
    expect(await prefs.lireSport(), 'tennis');
  });

  test('theme enregistre puis relu', () async {
    final PreferencesLocal prefs = PreferencesLocal();
    await prefs.ecrireTheme('sombre');
    expect(await prefs.lireTheme(), 'sombre');
  });
}
