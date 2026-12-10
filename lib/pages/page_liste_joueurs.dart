import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/classement.dart';
import 'package:synthese_app_sport_yl/utils/recherche.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class PageListeJoueurs extends StatefulWidget {
  const PageListeJoueurs({super.key});

  @override
  State<PageListeJoueurs> createState() => _PageListeJoueursState();
}

class _PageListeJoueursState extends State<PageListeJoueurs> {
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Joueurs')),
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
              final List<LigneClassement> lignes = calculerClassement(liste);

              if (lignes.isEmpty) {
                return EtatVide(
                  message: 'Aucun joueur pour le moment',
                  icone: Icons.people_outline,
                );
              }

              final String recherche = normaliser(_recherche);
              final List<LigneClassement> filtres =
                  lignes
                      .where(
                        (LigneClassement ligne) =>
                            normaliser(ligne.nom).contains(recherche),
                      )
                      .toList()
                    ..sort(
                      (LigneClassement a, LigneClassement b) =>
                          a.nom.toLowerCase().compareTo(b.nom.toLowerCase()),
                    );

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(15),
                    child: SearchBar(
                      hintText: 'Rechercher un joueur',
                      leading: Icon(Icons.search),
                      onChanged: (String valeur) {
                        setState(() => _recherche = valeur);
                      },
                    ),
                  ),
                  Expanded(
                    child: filtres.isEmpty
                        ? EtatVide(
                            message: 'Aucun joueur ne correspond',
                            icone: Icons.search_off,
                          )
                        : ListView.separated(
                            itemCount: filtres.length,
                            separatorBuilder: (
                              BuildContext context,
                              int index,
                            ) => Divider(),
                            itemBuilder: (BuildContext context, int index) {
                              final LigneClassement ligne = filtres[index];

                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text(
                                    ligne.nom.substring(0, 1).toUpperCase(),
                                  ),
                                ),
                                title: Text(ligne.nom),
                                subtitle: Text(
                                  '${ligne.matchJouer} match - '
                                  '${ligne.nombreVictoires} - victoires',
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (BuildContext context) =>
                                          PageJoueur(
                                            nom: ligne.nom,
                                            ligne: ligne,
                                          ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
      ),
    );
  }
}
