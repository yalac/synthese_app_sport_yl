import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';

abstract class DatabaseService {
  Future<int> ajouterMatch(EnregistrementMatch match);
  Future<List<EnregistrementMatch>> lireMatchs();
  Future<void> ajouterJoueur(String nom);
  Future<List<String>> lireJoueurs();
  Future<void> modifierMatch(EnregistrementMatch match);
  Future<void> supprimerUnMatch(int id);
  Future<void> supprimerTousLesMatchs();
  Future<void> supprimerTousLesJoueurs();
  Future<void> supprimerJoueur(String nom);
  Future<List<String>> lireNomsCatalogue();
}
