import 'package:get_it/get_it.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/preferences_local.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';
import 'package:synthese_app_sport_yl/services/sqlite_database_service.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<ServicePreferences>(() => PreferencesLocal());
  getIt.registerLazySingleton<DatabaseService>(() => SqliteDatabaseService());
}
