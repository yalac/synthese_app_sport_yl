import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/services/sqlite_database_service.dart';

EnregistrementMatch creerMatch({DateTime? date}) {
  return EnregistrementMatch(
    sport: Sport.sportParId('tennis')!,
    scoreEquipe1: 2,
    scoreEquipe2: 1,
    date: date ?? DateTime(2026, 1, 10),
    duree: 600,
    commentaire: 'Bien jouer',
    sets: [ScoreSet(score1: 6, score2: 4), ScoreSet(score1: 6, score2: 3)],
    joueurs: [
      Joueur(nom: 'Yanis', equipe: 1),
      Joueur(nom: 'Ali', equipe: 2),
    ],
  );
}

void main() {
  late Directory dossier;
  late SqliteDatabaseService service;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    databaseFactory = databaseFactoryFfi;
    dossier = await Directory.systemTemp.createTemp('app_sport_test');
    await databaseFactory.setDatabasesPath(dossier.path);
    service = SqliteDatabaseService();
  });

  tearDown(() async {
    final Database db = await service.database;
    await db.close();
    await databaseFactory.deleteDatabase(join(dossier.path, 'app_sport.db'));
    await dossier.delete(recursive: true);
  });

  test('une base neuve ne contient aucun match', () async {
    expect(await service.lireMatchs(), isEmpty);
  });

  test('ajouterMatch enregistre le match et ses joueurs', () async {
    final int id = await service.ajouterMatch(creerMatch());
    final List<EnregistrementMatch> matchs = await service.lireMatchs();

    expect(id, 1);
    expect(matchs, hasLength(1));
    expect(matchs.first.sport.id, 'tennis');
    expect(matchs.first.scoreEquipe1, 2);
    expect(matchs.first.setsAfficher, '6-4, 6-3');
    expect(matchs.first.duree, 600);
    expect(matchs.first.commentaire, 'Bien jouer');
    expect(matchs.first.joueurs, hasLength(2));
  });

  test('lireMatch trie les matchs par date decroissant', () async {
    await service.ajouterMatch(creerMatch());
    await service.ajouterMatch(creerMatch(date: DateTime(2026, 5, 1)));
    final List<EnregistrementMatch> matchs = await service.lireMatchs();

    expect(matchs, hasLength(2));
    expect(matchs.first.date, DateTime(2026, 5, 1));
  });

  test('lireMatch ignore une ligne au sport inconnu', () async {
    final Database db = await service.database;
    await db.insert('matchs', {
      'sport': 'inconnu',
      'score1': 1,
      'score2': 0,
      'date': DateTime(2026, 1, 1).toIso8601String(),
    });
    expect(await service.lireMatchs(), isEmpty);
  });

  test('modifierMatch met a jour le score et le commentaire', () async {
    final int id = await service.ajouterMatch(creerMatch());
    final EnregistrementMatch match = (await service.lireMatchs()).first;

    await service.modifierMatch(
      match.copyWith(scoreEquipe1: 3, commentaire: 'Revanche'),
    );
    final EnregistrementMatch modifie = (await service.lireMatchs()).first;

    expect(modifie.id, id);
    expect(modifie.scoreEquipe1, 3);
    expect(modifie.commentaire, 'Revanche');
  });

  test('modifierMatch met aussi a jour les joueurs', () async {
    final int id = await service.ajouterMatch(creerMatch());
    final EnregistrementMatch match = (await service.lireMatchs()).first;

    await service.modifierMatch(
      match.copyWith(
        joueurs: [
          Joueur(nom: 'Yanis', equipe: 1),
          Joueur(nom: 'Sam', equipe: 2),
        ],
      ),
    );

    final EnregistrementMatch modifie = (await service.lireMatchs()).first;

    expect(modifie.id, id);
    expect(modifie.joueurs, hasLength(2));
    expect(modifie.nomEquipe(2), 'Sam');
  });

  test('ajouterJoueur remplit le catalogue sans doublon', () async {
    await service.ajouterJoueur('Yanis');
    await service.ajouterJoueur('Ali');
    await service.ajouterJoueur('Yanis');

    expect(await service.lireJoueurs(), ['Ali', 'Yanis']);
    expect(await service.lireNomsCatalogue(), ['Ali', 'Yanis']);
  });

  test('supprimerUnMatch retire le match et ses joueurs', () async {
    final int id = await service.ajouterMatch(creerMatch());
    await service.supprimerUnMatch(id);

    expect(await service.lireMatchs(), isEmpty);
    final Database db = await service.database;
    expect(await db.query('joueurs'), isEmpty);
  });

  test('supprimerTousLesMatch vide la table', () async {
    await service.ajouterMatch(creerMatch());
    await service.ajouterMatch(creerMatch());
    await service.supprimerTousLesMatchs();

    expect(await service.lireMatchs(), isEmpty);
  });

  test('onUpgrade migre la base de la version 1', () async {
    final String chemin = join(dossier.path, 'app-sport.db');
    final Database ancienne = await databaseFactory.openDatabase(
      chemin,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE matchs(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              sport TEXT NOT NULL,
              score1 INTEGER NOT NULL,
              score2 INTEGER NOT NULL,
              date TEXT NOT NULL
            )
            ''');
        },
      ),
    );
    await ancienne.close();
    expect(await service.lireMatchs(), isEmpty);

    final Database db = await service.database;
    expect(await db.getVersion(), 6);

    final List<Map<String, Object?>> colonnes = await db.rawQuery(
      'PRAGMA table_info(matchs)',
    );
    final List<Object?> noms = [
      for (final Map<String, Object?> c in colonnes) c['name'],
    ];
    expect(noms, containsAll(<String>['sets', 'duree', 'commentaire']));
  });

  test('supprimerTousLesJoueurs vide le catalogue', () async {
    await service.ajouterJoueur('Yanis');
    await service.ajouterJoueur('Ali');
    await service.ajouterMatch(creerMatch());

    await service.supprimerTousLesJoueurs();

    expect(await service.lireJoueurs(), isEmpty);
    expect(await service.lireMatchs(), hasLength(1));
  });

  test('supprimerJoueur efface un nom du catalogue', () async {
    await service.ajouterJoueur('Yanis');
    await service.ajouterJoueur('Ali');

    await service.supprimerJoueur('Yanis');

    expect(await service.lireJoueurs(), ['Ali']);
  });
}
