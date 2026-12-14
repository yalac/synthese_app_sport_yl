import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/preferences_local.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';
import 'package:synthese_app_sport_yl/services/sqlite_database_service.dart';

void main() {
  tearDown(() async {
    await resetLocator();
  });

  test('setupLocator enregistre les deux services', () {
    setupLocator();
    expect(getIt<ServicePreferences>(), isA<PreferencesLocal>());
    expect(getIt<DatabaseService>(), isA<SqliteDatabaseService>());
  });

  test('setupLocator ne remplace pas un service deja enregistre', () {
    setupLocator();
    final ServicePreferences premier = getIt<ServicePreferences>();

    setupLocator();
    expect(identical(getIt<ServicePreferences>(), premier), isTrue);
  });
}
