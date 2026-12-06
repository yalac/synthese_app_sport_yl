import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BaseDonnees {
  Database? _database;

  Future<Database> get database async {
    _database ?? await _ouvrir();
    return _database!;
  }

  Future<Database> _ouvrir() async {
    final String chemin = join(await getDatabasesPath(), 'app-sport.db');
    print('Chemin bd : $chemin');

    return openDatabase(
      chemin,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE matchs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sport TEXT NOT NULL,
            score1 INTEGER NOT NULL,
            score2 INTEGER NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
