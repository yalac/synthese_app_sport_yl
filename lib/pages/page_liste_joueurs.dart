import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/classement.dart';
import 'package:synthese_app_sport_yl/utils/texte.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class DonneesJoueurs {
  const DonneesJoueurs({
    this.matchs = const <EnregistrementMatch>[],
    this.catalogue = const <String>[],
  });

  final List<EnregistrementMatch> matchs;
  final List<String> catalogue;
}

class PageListeJoueurs extends StatefulWidget {
  const PageListeJoueurs({super.key});

  @override
  State<PageListeJoueurs> createState() => _PageListeJoueursState();
}

class _PageListeJoueursState extends State<PageListeJoueurs> {
  String _recherche = '';

  Future<DonneesJoueurs> _charger(MatchsProvider provider) async {
    return DonneesJoueurs(
      matchs: await provider.matchs,
      catalogue: await provider.catalogue,
    );
  }

  List<LigneClassement> _fusionner(
    List<EnregistrementMatch> matchs,
    List<String> catalogue,
  ) {
    final Set<String> connus = {
      for (final String nom in catalogue) nom.toLowerCase(),
    };

    final List<LigneClassement> lignes =
        calculerClassement(
              matchs
                  .where(
                    (EnregistrementMatch match) => match.joueurs.isNotEmpty,
                  )
                  .toList(),
            )
            .where(
              (LigneClassement ligne) =>
                  connus.contains(ligne.nom.toLowerCase()),
            )
            .toList();

    final Set<String> affiches = {
      for (final LigneClassement ligne in lignes) ligne.nom.toLowerCase(),
    };

    for (final String nom in catalogue) {
      if (!affiches.contains(nom.toLowerCase())) {
        lignes.add(
          LigneClassement(nom: nom, nombreVictoires: 0, matchJouer: 0),
        );
      }
    }

    return lignes;
  }

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Joueurs')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Rechercher un joueur',
              leading: Icon(Icons.search),
              onChanged: (String valeur) {
                setState(() => _recherche = valeur);
              },
            ),
            Expanded(
              child: FutureBuilder<DonneesJoueurs>(
                future: _charger(provider),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<DonneesJoueurs> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        return EtatErreur(
                          onReessayer: () {
                            provider.charger();
                            provider.rechargerCatalogue();
                            setState(() {});
                          },
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return EtatChargement();
                      }

                      final DonneesJoueurs donnees =
                          snapshot.data ?? const DonneesJoueurs();

                      final List<LigneClassement> lignes = _fusionner(
                        donnees.matchs,
                        donnees.catalogue,
                      );

                      final String recherche = _recherche.trim().toLowerCase();

                      final List<LigneClassement> filtres = lignes
                          .where(
                            (LigneClassement ligne) =>
                                ligne.nom.toLowerCase().contains(recherche),
                          )
                          .toList();

                      if (lignes.isEmpty) {
                        return EtatVide(
                          message: 'Aucun joueur pour le moment',
                          icone: Icons.people_outline,
                        );
                      }

                      if (filtres.isEmpty) {
                        return EtatVide(
                          message: 'Aucun joueur ne correspond à ta recherche',
                          icone: Icons.search_off,
                        );
                      }

                      return ListView.separated(
                        itemCount: filtres.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            Divider(height: 1),
                        itemBuilder: (BuildContext context, int index) {
                          final LigneClassement ligne = filtres[index];
                          final String initiale = ligne.nom.isEmpty
                              ? '?'
                              : ligne.nom.substring(0, 1).toLowerCase();
                          final String motMatch = accorder(
                            ligne.matchJouer,
                            'match',
                            'matchs',
                          );
                          final String motVictoire = accorder(
                            ligne.nombreVictoires,
                            'victoire',
                            'victoires',
                          );

                          return ListTile(
                            leading: CircleAvatar(child: Text(initiale)),
                            title: Text(ligne.nom),
                            subtitle: Text(
                              '${ligne.matchJouer} $motMatch - '
                              '${ligne.nombreVictoires} $motVictoire',
                            ),
                            trailing: Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (BuildContext context) =>
                                      PageJoueur(nom: ligne.nom, ligne: ligne),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
