import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';

class PreferencesProvider extends ChangeNotifier {
  final ServicePreferences _service = getIt<ServicePreferences>();

  String _pseudo = '';
  String _sport = Sport.badminton.id;
  String _theme = 'systeme';
  Future<void>? _chargement;

  String get pseudo => _pseudo;
  String get sport => _sport;
  String get theme => _theme;

  PreferencesProvider() {
    charger();
  }

  Future<void> charger() => _chargement ??= _lire();

  Future<void> _lire() async {
    _pseudo = (await _service.lirePseudo()) ?? '';
    _sport = (await _service.lireSport()) ?? Sport.badminton.id;
    _theme = (await _service.lireTheme()) ?? 'systeme';
    notifyListeners();
  }

  Future<void> setPseudo(String valeur) async {
    _pseudo = valeur;
    notifyListeners();
    await _service.ecrirePseudo(valeur);
  }

  Future<void> setSport(String id) async {
    _sport = id;
    notifyListeners();
    await _service.ecrireSport(id);
  }

  ThemeMode get modeTheme {
    switch (_theme) {
      case 'clair':
        return ThemeMode.light;
      case 'sombre':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setTheme(String valeur) async {
    _theme = valeur;
    notifyListeners();
    await _service.ecrireTheme(valeur);
  }
}
