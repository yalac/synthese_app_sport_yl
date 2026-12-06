import 'package:get_it/get_it.dart';
import 'package:tp3_app_sport_yl/services/base_donnees.dart';
import 'package:tp3_app_sport_yl/services/preferences_local.dart';
import 'package:tp3_app_sport_yl/services/service_preferences.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<ServicePreferences>(() => PreferencesLocal());
  getIt.registerLazySingleton<BaseDonnees>(() => BaseDonnees());
}
