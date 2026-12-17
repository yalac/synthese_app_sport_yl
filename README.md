# Match Point — synthese_app_sport_yl

## Thème, type de projet et fonctionnalités

Application Flutter de comptage de score multi-sports. L'utilisateur choisit un sport (tennis, badminton, squash, padel, ping-pong), saisit deux joueurs, suit le match point par point, puis enregistre le résultat. L'application garde un historique, un classement des joueurs et un catalogue de joueurs.

Fonctionnalités :

- création d'un match : choix du sport, des deux équipes, ajout d'un joueur à la liste ;
- comptage du score : ajout et retrait de points, gestion des sets, chronomètre, règle des 2 points d'écart ;
- enregistrement du match avec commentaire, dans une base SQLite ;
- historique : recherche (SearchBar), modification du commentaire, suppression d'un match, annulation par SnackBar ;
- classement : victoires, défaites, pourcentage de victoires par joueur ;
- bilan d'un joueur : liste de ses matchs, modification du nom ;
- catalogue de joueurs : recherche, ajout, suppression ;
- paramètres : pseudo, sport par défaut, thème clair ou sombre, effacement des données.

## Architecture en couches

- `models` : les données (Sport, Joueur, ScoreSet, ConfigurationMatch, EnregistrementMatch, LigneClassement).
- `services` : l'accès aux données (DatabaseService / SqliteDatabaseService, ServicePreferences / PreferencesLocal).
- `providers` : l'état (MatchsProvider, JoueursProvider, PreferencesProvider, tous en ChangeNotifier).
- `pages` : les écrans.
- `widgets` : les composants réutilisables.
- `utils` : les calculs purs (classement, recherche, tri, format, texte).

Le flux va toujours dans ce sens : une page lit ou modifie un provider, le provider appelle un service, le service lit ou écrit la base ou les préférences.

## Pages et navigation

- `PagePrincipale` : barre de navigation à 6 onglets (Accueil, Nouveau match, Historique, Classement, Joueurs, Paramètres), contenu gardé par `IndexedStack`.
- `PageAccueil` : résumé et bouton `Nouveau match` qui ouvre `PageCreation`.
- `PageCreation` : ouvre `PageMatch` avec `Navigator.push`. `PageMatch` renvoie l'`EnregistrementMatch` avec `Navigator.pop`. La page l'enregistre et affiche un SnackBar.
- `PageHistorique` : ouvre `PageDetailMatch` avec l'identifiant du match.
- `PageListeJoueurs` et `PageClassement` : ouvrent `PageJoueur` avec le nom du joueur.
- `PageParametres` : pseudo, sport par défaut, thème, effacement.
- Dialogues : `AlertDialog` pour le pseudo, le nouveau joueur et les confirmations.
- Retour d'information : `SnackBar` après chaque enregistrement, modification ou suppression.

## Attributs des classes modèles

- `Sport` : `id`, `nom`, `setsPourGagner`, `pointsPourGagner`.
- `Joueur` : `id`, `nom`, `equipe`.
- `ScoreSet` : `score1`, `score2`.
- `ConfigurationMatch` : `sport`, `joueurs`.
- `EnregistrementMatch` : `id`, `joueurs`, `sets`, `sport`, `scoreEquipe1`, `scoreEquipe2`, `date`, `duree`, `commentaire`.
- `LigneClassement` : `nom`, `nombreVictoires`, `matchJouer`.

## Base SQLite

Base `app-sport.db`, version 6.

- `matchs` : `id` (clé primaire), `sport` (texte), `duree` (entier), `score1`, `score2`, `date` (ISO 8601), `sets` (texte `6-2;7-5`), `commentaire`.
- `joueurs` : `id`, `match_id` (clé étrangère vers `matchs.id`, suppression en cascade), `nom`, `equipe`.
- `joueurs_catalogue` : `id`, `nom` (unique).

Les écritures sont faites dans des transactions. Aucune API externe n'est utilisée.

## Préférences (shared_preferences)

- `pseudo` : nom de l'utilisateur.
- `sport` : sport par défaut.
- `theme` : thème clair ou sombre.

## get_it

`ServicePreferences` et `DatabaseService` sont enregistrés en `registerLazySingleton` dans `lib/locator.dart`. Un seul exemple de chaque service suffit (il n'y a qu'une base et qu'un fichier de préférences), et la création est reportée au premier usage. Les pages dépendent des interfaces, pas des classes concrètes, ce qui permet de les remplacer par des mocks dans les tests.

## Tests et mocks

Commande : `flutter test`. Les tests passent sans Internet et sans vraie base.

Fonctions testées :

- modèles : `toMap`, `fromMap`, `copyWith`, `ScoreSet.encoder`, `ScoreSet.decoder`, `Sport.sportParId`, `LigneClassement.pourcentageVictoire` ;
- services : `SqliteDatabaseService` (ajout, lecture, modification, suppression) et `PreferencesLocal` (pseudo, sport, thème) ;
- providers : `MatchsProvider`, `JoueursProvider`, `PreferencesProvider` ;
- utilitaires : classement, recherche, tri, format, texte ;
- pages : accueil, création, match, historique, détail, classement, joueurs, paramètres, principale ;
- widgets : carte match, équipe, chrono, bouton de score, commentaire, états vide, chargement et erreur.

Mocks créés :

- `MockDatabaseService` : simule la base SQLite.
- `MockPreferencesService` : simule `shared_preferences`.

## Rapport de couverture

Générer le rapport :

    flutter test --coverage

Le rapport est écrit dans `coverage/lcov.info`.

Calculer le pourcentage avec PowerShell :

    $lf=0;$lh=0;Get-Content coverage/lcov.info | ForEach-Object { if($_ -match '^LF:(\d+)'){$lf+=[int]$matches[1]} elseif($_ -match '^LH:(\d+)'){$lh+=[int]$matches[1]} }; "TOTAL : $lh / $lf = $([math]::Round(100*$lh/$lf,1)) %"

Couverture obtenue : **100%**.

## Captures d'écran

![Page d'accueil](captures/accueil.png)

![Page Nouveau match](captures/nouveau_match.png)

![Page Historique](captures/classement.png)

![Page Classement](captures/match_point.png)

## Lancement
    flutter create .
    flutter pub get
    flutter run -d windows


*README régider par IA*
