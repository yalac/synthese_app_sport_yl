import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/main.dart';
import 'package:synthese_app_sport_yl/pages/page_principale.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final Directory dossier = await Directory.systemTemp.createTemp('synthese');
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    await databaseFactory.setDatabasesPath(dossier.path);

    setupLocator();
  });

  testWidgets('affiche la page principale', (WidgetTester tester) async {
    await tester.pumpWidget(const MySportApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(PagePrincipale), findsOneWidget);
  });
}
