import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/pages/page_detail_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/recherche.dart';
import 'package:synthese_app_sport_yl/utils/tri.dart';
import 'package:synthese_app_sport_yl/widgets/carte_match.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  String _recherche = '';
  TriHistorique _tri = TriHistorique.date;

  Future<void> _supprimer(EnregistrementMatch match) async {
    final bool? ok = await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Supprimer ce match ?'),
        content: Text(
          '${match.sport.nom} : ${match.scoreEquipe1} - ${match.scoreEquipe2}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true || match.id == null) {
      return;
    }

    final MatchsProvider provider = context.read<MatchsProvider>();
    await provider.supprimerUn(match.id!);
    if (!mounted) {
      return;
    }

    provider.charger();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Historique')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Rechercher un sport',
              leading: Icon(Icons.search),
              backgroundColor: WidgetStatePropertyAll<Color?>(couleurs.surface),
              onChanged: (String valeur) {
                setState(() => _recherche = valeur);
              },
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Trier par :',
                  style: TextStyle(fontSize: 12, color: couleurs.outline),
                ),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: couleurs.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: DropdownButton<TriHistorique>(
                    value: _tri,
                    underline: SizedBox.shrink(),
                    iconEnabledColor: couleurs.onSecondaryContainer,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: couleurs.onSecondaryContainer,
                    ),
                    items: <DropdownMenuItem<TriHistorique>>[
                      DropdownMenuItem<TriHistorique>(
                        value: TriHistorique.date,
                        child: Text('Date'),
                      ),
                      DropdownMenuItem<TriHistorique>(
                        value: TriHistorique.score,
                        child: Text('Score'),
                      ),
                    ],
                    onChanged: (TriHistorique? valeur) {
                      setState(() => _tri = valeur ?? TriHistorique.date);
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: FutureBuilder<List<EnregistrementMatch>>(
                future: provider.matchs,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<EnregistrementMatch>> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        debugPrint('ERREUR: ${snapshot.error}');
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

                      final String recherche = normaliser(_recherche);
                      final List<EnregistrementMatch> filtres = liste
                          .where(
                            (EnregistrementMatch match) =>
                                normaliser(match.sport.nom).contains(recherche),
                          )
                          .toList();

                      final List<EnregistrementMatch> filtresTries =
                          trierMatchs(filtres, _tri);

                      if (liste.isEmpty) {
                        return EtatVide(
                          message: 'Aucun match enregistré',
                          icone: Icons.history,
                        );
                      }

                      if (filtres.isEmpty) {
                        return EtatVide(
                          message: 'Aucun match ne correspond à ta recherche',
                          icone: Icons.search_off,
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.only(bottom: 12),
                        itemCount: filtresTries.length,
                        itemBuilder: (context, index) {
                          final match = filtresTries[index];
                          return CarteMatch(
                            match: match,
                            onSupprimer: () => _supprimer(match),
                            onOuvrir: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PageDetailMatch(match: match),
                                ),
                              );
                              if (!mounted) {
                                return;
                              }
                              setState(() {});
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
