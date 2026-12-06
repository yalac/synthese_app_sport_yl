import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:tp3_app_sport_yl/locator.dart';
import 'package:tp3_app_sport_yl/providers/matchs_provider.dart';
import 'package:tp3_app_sport_yl/providers/preferences_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  setupLocator();
  runApp(MySportApp());
}

class MySportApp extends StatelessWidget {
  const MySportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PreferencesProvider(),
      child: ChangeNotifierProvider(
        create: (_) => MatchsProvider(),
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: Text('Match Point')),
            body: Center(child: Text("Service et base prêt")),
          ),
        ),
      ),
    );
  }
}
