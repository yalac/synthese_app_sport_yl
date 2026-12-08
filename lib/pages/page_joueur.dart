import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_detail_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/widgets/carte_match.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class PageJoueur extends StatefulWidget {
  const PageJoueur({super.key, required this.nom, required this.ligne});

  final String nom;
  final LigneClassement ligne;

  @override
  State<PageJoueur> createState() => _PageJoueurState();
}

class _PageJoueurState extends State<PageJoueur> {
  bool _aGagne(EnregistrementMatch match) {
    for (final Joueur joueur in match.joueurs) {
      if (joueur.nom == widget.nom) {
        return (joueur.equipe == 1) == match.equipeUneGagne;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.nom)),
      body: FutureBuilder(
        future: provider.matchs,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EnregistrementMatch>> snapshot,
            ) {
              if (snapshot.hasError) {
                return EtatErreur(
                  onReessayer: () {
                    provider.charger();
                    setState(() {});
                  },
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return EtatChargement();
              }

              final List<EnregistrementMatch> liste =
                  snapshot.data ?? <EnregistrementMatch>[];

              final List<EnregistrementMatch> sesMatch = liste
                  .where(
                    (EnregistrementMatch match) => match.joueurs.any(
                      (Joueur joueur) => joueur.nom == widget.nom,
                    ),
                  )
                  .toList();

              final List<EnregistrementMatch> recents =
                  List<EnregistrementMatch>.of(sesMatch)..sort(
                    (EnregistrementMatch a, EnregistrementMatch b) =>
                        b.date.compareTo(a.date),
                  );

              final List<bool> forme = <bool>[
                for (final EnregistrementMatch match in recents.take(5))
                  _aGagne(match),
              ];

              return ListView(
                children: [
                  Card(
                    margin: EdgeInsets.all(15),
                    child: Padding(
                      padding: EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bilan',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 10),
                          Text(
                            '${widget.ligne.matchJouer} match joués - '
                            '${widget.ligne.nombreVictoires} victoires - '
                            '${widget.ligne.defaites} défaites - '
                            '${widget.ligne.pourcentageVictoire}% de victoires - ',
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (forme.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(15, 0, 15, 10),
                      child: Row(
                        children: [
                          Text('Forme récente : '),

                          for (final bool gagne in forme)
                            Padding(
                              padding: EdgeInsets.only(right: 5),
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: gagne
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.error,
                                child: Text(
                                  gagne ? 'V' : 'D',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: gagne
                                        ? Theme.of(context)
                                              .colorScheme
                                              .onPrimary
                                        : Theme.of(context).colorScheme.onError,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                  if (sesMatch.isEmpty)
                    EtatVide(
                      message: 'Aucun match pour ce joueur',
                      icone: Icons.sports,
                    )
                  else
                    for (final EnregistrementMatch match in sesMatch)
                      CarteMatch(
                        match: match,
                        onOuvrir: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) =>
                                  PageDetailMatch(match: match),
                            ),
                          );
                        },
                      ),
                ],
              );
            },
      ),
    );
  }
}
