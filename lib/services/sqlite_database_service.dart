import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/services/database_service.dart';

class SqliteDatabaseService implements DatabaseService {
  Database? _database;

  Future<Database> get database async {
    final Database? existante = _database;
    if (existante != null) {
      return existante;
    }
    final Database ouverte = await _ouvrir();
    _database = ouverte;
    return ouverte;
  }

  Future<Database> _ouvrir() async {
    final String chemin = join(await getDatabasesPath(), 'app-sport.db');

    return openDatabase(
      chemin,
      version: 6,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE matchs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sport TEXT NOT NULL,
            duree INTEGER NOT NULL DEFAULT 0,
            score1 INTEGER NOT NULL,
            score2 INTEGER NOT NULL,
            date TEXT NOT NULL,
            sets TEXT,
            commentaire TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE joueurs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            match_id INTEGER NOT NULL,
            nom TEXT NOT NULL,
            equipe INTEGER NOT NULL,
            FOREIGN KEY (match_id) REFERENCES matchs (id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE joueurs_catalogue (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL UNIQUE
          )
          ''');
      },
      onUpgrade: (Database db, int ancienne, int nouvelle) async {
        if (ancienne < 2) {
          await db.execute('''
            CREATE TABLE joueurs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              match_id INTEGER NOT NULL,
              nom TEXT NOT NULL,
              equipe INTEGER NOT NULL,
              FOREIGN KEY (match_id) REFERENCES matchs (id) ON DELETE CASCADE
            )
          ''');
        }
        if (ancienne < 3) {
          await db.execute('''
            CREATE TABLE  joueurs_catalogue (
              id INTEGER  PRIMARY KEY AUTOINCREMENT,
              nom TEXT NOT NULL UNIQUE
            )
            ''');
        }
        if (ancienne < 4) {
          await db.execute('ALTER TABLE matchs ADD COLUMN sets TEXT');
        }
        if (ancienne < 5) {
          await db.execute(
            'ALTER TABLE matchs ADD COLUMN duree INTEGER NOT NULL DEFAULT 0',
          );
        }
        if (ancienne < 6) {
          await db.execute(
            "ALTER TABLE matchs ADD COLUMN commentaire TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  @override
  Future<int> ajouterMatch(EnregistrementMatch match) async {
    final Database db = await database;

    return db.transaction<int>((Transaction txn) async {
      final int id = await txn.insert('matchs', match.toMap());

      for (final Joueur joueur in match.joueurs) {
        await txn.insert('joueurs', {'match_id': id, ...joueur.toMap()});
      }

      return id;
    });
  }

  @override
  Future<List<EnregistrementMatch>> lireMatchs() async {
    final Database db = await database;
    final List<EnregistrementMatch> resultat = [];
    final List<Map<String, Object?>> lignes = await db.query(
      'matchs',
      orderBy: 'date DESC',
    );

    for (final Map<String, Object?> ligne in lignes) {
      final int id = ligne['id'] as int;
      final List<Map<String, Object?>> lignesJoueurs = await db.query(
        'joueurs',
        where: 'match_id = ?',
        whereArgs: [id],
        orderBy: 'equipe ASC',
      );

      final EnregistrementMatch? match = EnregistrementMatch.fromMap(
        ligne,
        joueurs: [
          for (final Map<String, Object?> joueur in lignesJoueurs)
            Joueur.fromMap(joueur),
        ],
      );
      if (match == null) {
        continue;
      }
      resultat.add(match);
    }

    return resultat;
  }

  @override
  Future<void> ajouterJoueur(String nom) async {
    final Database db = await database;
    await db.insert('joueurs_catalogue', {
      'nom': nom,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<List<String>> lireJoueurs() async {
    final Database db = await database;
    final List<Map<String, Object?>> lignes = await db.query(
      'joueurs_catalogue',
      orderBy: 'nom ASC',
    );
    return [
      for (final Map<String, Object?> ligne in lignes) ligne['nom'] as String,
    ];
  }

  @override
  Future<void> modifierMatch(EnregistrementMatch match) async {
    final Database db = await database;

    await db.transaction<void>((Transaction txn) async {
      await txn.update(
        'matchs',
        match.toMap(),
        where: 'id = ?',
        whereArgs: [match.id],
      );

      await txn.delete('joueurs', where: 'match_id = ?', whereArgs: [match.id]);

      for (final Joueur joueur in match.joueurs) {
        await txn.insert('joueurs', {'match_id': match.id, ...joueur.toMap()});
      }
    });
  }

  @override
  Future<void> supprimerUnMatch(int id) async {
    final Database db = await database;
    await db.delete('joueurs', where: 'match_id = ?', whereArgs: [id]);
    await db.delete('matchs', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> supprimerTousLesMatchs() async {
    final Database db = await database;
    await db.delete('joueurs');
    await db.delete('matchs');
  }

  @override
  Future<void> supprimerTousLesJoueurs() async {
    final Database db = await database;
    await db.delete('joueurs_catalogue');
  }

  @override
  Future<void> supprimerJoueur(String nom) async {
    final Database db = await database;
    await db.delete('joueurs_catalogue', where: 'nom = ?', whereArgs: [nom]);
  }

  @override
  Future<List<String>> lireNomsCatalogue() => lireJoueurs();
}
