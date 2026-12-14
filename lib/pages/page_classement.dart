import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_joueur.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/classement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_chargement.dart';
import 'package:synthese_app_sport_yl/widgets/etat_erreur.dart';
import 'package:synthese_app_sport_yl/widgets/etat_vide.dart';

class PageClassement extends StatefulWidget {
  const PageClassement({super.key});

  @override
  State<PageClassement> createState() => _PageClassementState();
}

class _PageClassementState extends State<PageClassement> {
  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    final bool sombre = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text('Classement')),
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

              final List<LigneClassement> lignes = calculerClassement(
                liste
                    .where(
                      (EnregistrementMatch match) => match.joueurs.isNotEmpty,
                    )
                    .toList(),
              );

              if (lignes.isEmpty) {
                return EtatVide(
                  message: 'Aucun match joué pour le moment',
                  icone: Icons.emoji_events_outlined,
                );
              }

              return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints contraintes) {
                  final double largeur = contraintes.maxWidth - 32;

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Touche un joueur pour voir son bilan',
                          style: TextStyle(
                            fontSize: 12,
                            color: couleurs.outline,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: couleurs.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sombre
                                  ? Color(0x33FFFFFF)
                                  : Color(0x14000000),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: largeur < 0 ? 0 : largeur,
                                ),
                                child: DataTable(
                                  showCheckboxColumn: false,
                                  headingRowColor:
                                      WidgetStatePropertyAll<Color?>(
                                        couleurs.primaryContainer,
                                      ),
                                  headingTextStyle: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: couleurs.onPrimaryContainer,
                                  ),
                                  dataTextStyle: TextStyle(
                                    fontSize: 13,
                                    color: couleurs.onSurface,
                                  ),
                                  headingRowHeight: 44,
                                  dataRowMinHeight: 44,
                                  dataRowMaxHeight: 52,
                                  columnSpacing: 26,
                                  horizontalMargin: 16,
                                  columns: [
                                    DataColumn(label: Text('#')),
                                    DataColumn(label: Text('Joueur')),
                                    DataColumn(label: Text('J')),
                                    DataColumn(label: Text('V')),
                                    DataColumn(label: Text('D')),
                                    DataColumn(label: Text('%')),
                                  ],
                                  rows: [
                                    for (int i = 0; i < lignes.length; i++)
                                      DataRow(
                                        onSelectChanged: (bool? selectionne) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                              builder: (context) => PageJoueur(
                                                nom: lignes[i].nom,
                                                ligne: lignes[i],
                                              ),
                                            ),
                                          );
                                        },
                                        cells: [
                                          DataCell(
                                            Container(
                                              width: 26,
                                              height: 26,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: i == 0
                                                    ? couleurs.primary
                                                    : couleurs.primaryContainer,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '${i + 1}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: i == 0
                                                      ? couleurs.onPrimary
                                                      : couleurs
                                                            .onPrimaryContainer,
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(Text(lignes[i].nom)),
                                          DataCell(
                                            Text('${lignes[i].matchJouer}'),
                                          ),
                                          DataCell(
                                            Text(
                                              '${lignes[i].nombreVictoires}',
                                            ),
                                          ),
                                          DataCell(
                                            Text('${lignes[i].defaites}'),
                                          ),
                                          DataCell(
                                            Text(
                                              '${lignes[i].pourcentageVictoire}%',
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
      ),
    );
  }
}
