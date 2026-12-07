import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  late Future<List<EnregistrementMatch>> _futur;
  String _recherche = '';

  @override
  void initState() {
    super.initState();
    _futur = context.read<MatchsProvider>().matchs;
  }

  String _date(DateTime date) {
    final String jour = date.day.toString().padLeft(2, '0');
    final String mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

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

    setState(() {
      _futur = provider.matchs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historique')),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Rechercher un sport',
              leading: Icon(Icons.search),
              onChanged: (String valeur) {
                setState(() => _recherche = valeur);
              },
            ),
            Expanded(
              child: FutureBuilder<List<EnregistrementMatch>>(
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
                              Text('Impossible de lire la base de données'),
                              SizedBox(height: 15),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _futur = context
                                        .read<MatchsProvider>()
                                        .matchs;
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

                      final String recherche = _recherche.trim().toLowerCase();
                      final List<EnregistrementMatch> filtres = liste
                          .where(
                            (EnregistrementMatch match) => match.sport.nom
                                .toLowerCase()
                                .contains(recherche),
                          )
                          .toList();

                      if (filtres.isEmpty) {
                        return Center(child: Text('Aucun match enregistré'));
                      }

                      if (liste.isEmpty) {
                        return Center(child: Text('Aucun match enregistré'));
                      }

                      return ListView.builder(
                        itemCount: liste.length,
                        itemBuilder: (BuildContext context, int i) {
                          final EnregistrementMatch match = liste[i];
                          return Card(
                            child: ListTile(
                              title: Text(
                                '${match.sport.nom} : ${match.scoreEquipe1} - ${match.scoreEquipe2}',
                              ),
                              subtitle: Text(_date(match.date)),
                              trailing: IconButton(
                                icon: Icon(Icons.delete),
                                onPressed: () => _supprimer(match),
                              ),
                            ),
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
