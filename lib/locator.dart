import 'package:get_it/get_it.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/preferences_local.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';
import 'package:synthese_app_sport_yl/services/sqlite_database_service.dart';

final getIt = GetIt.instance;

void setupLocator() {
  if (!getIt.isRegistered<ServicePreferences>()) {
    getIt.registerLazySingleton<ServicePreferences>(() => PreferencesLocal());
  }
  if (!getIt.isRegistered<DatabaseService>()) {
    getIt.registerLazySingleton<DatabaseService>(() => SqliteDatabaseService());
  }
}

Future<void> resetLocator() => getIt.reset();
