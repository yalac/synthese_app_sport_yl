import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';

abstract class DatabaseService {
  Future<int> ajouterMatch(EnregistrementMatch);
  Future<List<EnregistrementMatch>> lireMatch();
  Future<void> supprimerUnMatch(int id);
  Future<void> supprimerTousLesMatch();
}
