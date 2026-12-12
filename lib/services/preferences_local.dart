import 'package:shared_preferences/shared_preferences.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';

class PreferencesLocal implements ServicePreferences {
  static const String clePseudo = 'pseudo';
  static const String cleSport = 'sport';
  static const String cleTheme = 'theme';

  @override
  Future<String?> lirePseudo() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(clePseudo);
  }

  @override
  Future<void> ecrirePseudo(String pseudo) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(clePseudo, pseudo);
  }

  @override
  Future<String?> lireSport() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(cleSport);
  }

  @override
  Future<void> ecrireSport(String sport) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(cleSport, sport);
  }

  @override
  Future<String?> lireTheme() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(cleTheme);
  }

  @override
  Future<void> ecrireTheme(String theme) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(cleTheme, theme);
  }
}
