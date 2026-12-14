import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:synthese_app_sport_yl/locator.dart';
import 'package:synthese_app_sport_yl/pages/page_principale.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

// coverage:ignore-start
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  setupLocator();
  runApp(MySportApp());
}
// coverage:ignore-end

class MySportApp extends StatelessWidget {
  const MySportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PreferencesProvider(),
      child: ChangeNotifierProvider(
        create: (_) => MatchsProvider(),
        child: ChangeNotifierProvider(
          create: (_) => JoueursProvider(),
          child: Consumer<PreferencesProvider>(
            builder:
                (
                  BuildContext context,
                  PreferencesProvider prefs,
                  Widget? child,
                ) {
                  return MaterialApp(
                    theme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
                    ),
                    darkTheme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(
                        seedColor: Colors.teal,
                        brightness: Brightness.dark,
                      ),
                    ),
                    themeMode: prefs.modeTheme,
                    home: PagePrincipale(),
                  );
                },
          ),
        ),
      ),
    );
  }
}
