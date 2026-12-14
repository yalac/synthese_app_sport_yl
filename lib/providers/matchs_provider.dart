import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';

class MatchsProvider extends ChangeNotifier {
  MatchsProvider() {
    _instance = this;
  }

  static MatchsProvider? _instance;

  /// Dernier provider actif. Il sert a prevenir les autres providers.
  static MatchsProvider? get instance => _instance;

  final DatabaseService _baseDonnees = getIt<DatabaseService>();
  Future<List<EnregistrementMatch>>? _future;
  Future<List<String>>? _catalogue;

  Future<List<EnregistrementMatch>> get matchs =>
      _future ??= _baseDonnees.lireMatchs();

  Future<List<String>> get catalogue =>
      _catalogue ??= _baseDonnees.lireNomsCatalogue();

  void charger() {
    _future = null;
    notifyListeners();
  }

  void rechargerCatalogue() {
    _catalogue = null;
    notifyListeners();
  }

  Future<void> recharger() async {
    _future = _baseDonnees.lireMatchs();
    notifyListeners();
  }

  Future<int> ajouter(EnregistrementMatch match) async {
    final int id = await _baseDonnees.ajouterMatch(match);
    _future = _baseDonnees.lireMatchs();
    rechargerCatalogue();
    notifyListeners();
    return id;
  }

  Future<void> modifierMatch(EnregistrementMatch match) async {
    await _baseDonnees.modifierMatch(match);
    _future = _baseDonnees.lireMatchs();
    notifyListeners();
  }

  Future<void> supprimerUn(int id) async {
    await _baseDonnees.supprimerUnMatch(id);
    _future = _baseDonnees.lireMatchs();
    notifyListeners();
  }

  Future<void> supprimerTous() async {
    await _baseDonnees.supprimerTousLesMatchs();
    _future = _baseDonnees.lireMatchs();
    notifyListeners();
  }
}
