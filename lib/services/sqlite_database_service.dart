import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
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
      version: 2,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE matchs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sport TEXT NOT NULL,
            score1 INTEGER NOT NULL,
            score2 INTEGER NOT NULL,
            date TEXT NOT NULL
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
      },
    );
  }

  @override
  Future<int> ajouterMatch(EnregistrementMatch match) async {
    final Database db = await database;

    return db.transaction<int>((Transaction txn) async {
      final int id = await txn.insert('matchs', {
        'sport': match.sport.id,
        'score1': match.scoreEquipe1,
        'score2': match.scoreEquipe2,
        'date': match.date.toIso8601String(),
      });

      for (final Joueur joueur in match.joueurs) {
        await txn.insert('joueurs', {
          'match_id': id,
          'nom': joueur.nom,
          'equipe': joueur.equipe,
        });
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
      final Sport? sport = Sport.sportParId(ligne['sport'] as String);

      if (sport == null) {
        continue;
      }
      final int id = ligne['id'] as int;
      final List<Map<String, Object?>> lignesJoueurs = await db.query(
        'joueurs',
        where: 'match_id = ?',
        whereArgs: [id],
        orderBy: 'equipe ASC',
      );
      resultat.add(
        EnregistrementMatch(
          id: id,
          sport: sport,
          scoreEquipe1: ligne['score1'] as int,
          scoreEquipe2: ligne['score2'] as int,
          date: DateTime.parse(ligne['date'] as String),
          joueurs: [
            for (final Map<String, Object?> joueur in lignesJoueurs)
              Joueur(
                nom: joueur['nom'] as String,
                equipe: joueur['equipe'] as int,
              ),
          ],
        ),
      );
    }

    return resultat;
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
}
