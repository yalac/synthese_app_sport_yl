import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';
import 'package:synthese_app_sport_yl/services/service_preferences.dart';

import '../mocks/mock_database_service.dart';
import '../mocks/mock_preferences_service.dart';
import 'setup_test_locator.dart';

void main() {
  setUp(setupTestLocator);

  test('le locator fournit les deux mock', () {
    expect(getIt<DatabaseService>(), isA<MockDatabaseService>());
    expect(getIt<ServicePreferences>(), isA<MockPreferencesService>());
  });
}
