import 'package:get_it/get_it.dart';
import 'package:synthese_app_sport_yl/services/base_donnees.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/preferences_local.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<ServicePreferences>(() => PreferencesLocal());
  getIt.registerLazySingleton<DatabaseService>(() => BaseDonnees());
}
