import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';

class JoueursProvider extends ChangeNotifier {
  final DatabaseService _baseDonnees = getIt<DatabaseService>();
  Future<List<String>>? _future;
  Future<List<String>> get joueurs => _future ??= _baseDonnees.lireJoueurs();

  Future<void> ajouter(String nom) async {
    await _baseDonnees.ajouterJoueur(nom);
    _future = _baseDonnees.lireJoueurs();
    MatchsProvider.instance?.rechargerCatalogue();
    notifyListeners();
  }

  Future<void> supprimerTous() async {
    await _baseDonnees.supprimerTousLesJoueurs();
    _future = _baseDonnees.lireJoueurs();
    MatchsProvider.instance?.rechargerCatalogue();
    notifyListeners();
  }

  Future<void> supprimer(String nom) async {
    await _baseDonnees.supprimerJoueur(nom);
    _future = _baseDonnees.lireJoueurs();
    MatchsProvider.instance?.rechargerCatalogue();
    notifyListeners();
  }
}
