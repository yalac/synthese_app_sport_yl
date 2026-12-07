import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/ligne_classement.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/utils/classement.dart';

class PageClassement extends StatefulWidget {
  const PageClassement({super.key});

  @override
  State<PageClassement> createState() => _PageClassementState();
}

class _PageClassementState extends State<PageClassement> {
  late Future<List<EnregistrementMatch>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = context.read<MatchsProvider>().matchs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Classement')),
      body: FutureBuilder(
        future: _futur,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EnregistrementMatch>> snapshot,
            ) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Impossible de charger la base de données'),
                      SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _futur = context.read<MatchsProvider>().matchs;
                          });
                        },
                        child: Text('Réessayer'),
                      ),
                    ],
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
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
                return Center(child: Text('Aucun match jouer'));
              }

              return SingleChildScrollView(
                child: DataTable(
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
                        cells: [
                          DataCell(Text('${i + 1}')),
                          DataCell(Text(lignes[i].nom)),
                          DataCell(Text('${lignes[i].matchJouer}')),
                          DataCell(Text('${lignes[i].nombreVictoires}')),
                          DataCell(Text('${lignes[i].defaites}')),
                          DataCell(Text('${lignes[i].pourcentageVictoire}%')),
                        ],
                      ),
                  ],
                ),
              );
            },
      ),
    );
  }
}
