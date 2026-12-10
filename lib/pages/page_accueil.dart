import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key, required this.onOnglet});

  final ValueChanged<int> onOnglet;

  String _date(DateTime date) {
    final String jour = date.day.toString().padLeft(2, '0');
    final String mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

  Widget _resume(
    BuildContext context,
    AsyncSnapshot<List<EnregistrementMatch>> snapshot,
  ) {
    if (snapshot.hasError) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.error_outline),
          title: Text('Résumé indisponible'),
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.hourglass_empty),
          title: Text('Chargement...'),
        ),
      );
    }

    final List<EnregistrementMatch> liste =
        snapshot.data ?? <EnregistrementMatch>[];

    if (liste.isEmpty) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.sports),
          title: Text('Aucun match enregistré'),
          subtitle: Text('Commence par créer un match'),
        ),
      );
    }

    final EnregistrementMatch dernier = liste.reduce(
      (EnregistrementMatch a, EnregistrementMatch b) =>
          a.date.isAfter(b.date) ? a : b,
    );

    return Card(
      child: ListTile(
        leading: Icon(Icons.insights),
        title: Text(
          liste.length == 1
              ? '1 match enregistré'
              : '${liste.length} match enregistrés',
        ),
        subtitle: Text(
          'Dernier : ${dernier.sport.nom} le ${_date(dernier.date)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Accueil')),
      body: FutureBuilder(
        future: provider.matchs,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EnregistrementMatch>> snapshot,
            ) {
              return ListView(
                children: [
                  _resume(context, snapshot),
                  ElevatedButton(
                    onPressed: () => onOnglet(1),
                    child: Text('Nouveau match'),
                  ),
                  ElevatedButton(
                    onPressed: () => onOnglet(2),
                    child: Text('Historique'),
                  ),
                  ElevatedButton(
                    onPressed: () => onOnglet(3),
                    child: Text('Classement'),
                  ),
                  ElevatedButton(
                    onPressed: () => onOnglet(4),
                    child: Text('Joueurs'),
                  ),
                ],
              );
            },
      ),
    );
  }
}
