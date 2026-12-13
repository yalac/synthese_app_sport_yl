import 'package:mocktail/mocktail.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';

import '../mocks/mock_database_service.dart';
import '../mocks/mock_preferences_service.dart';

void setupTestLocator({
  MockDatabaseService? baseDonnees,
  MockPreferencesService? preferences,
}) {
  getIt.reset();

  getIt.registerSingleton<DatabaseService>(
    baseDonnees ?? MockDatabaseService(),
  );

  getIt.registerSingleton<ServicePreferences>(
    preferences ?? MockPreferencesService(),
  );

  registerFallbackValue(
    EnregistrementMatch(
      sport: Sport.listTousSports.first,
      scoreEquipe1: 0,
      scoreEquipe2: 0,
      date: DateTime(2026, 1, 1),
    ),
  );
}
