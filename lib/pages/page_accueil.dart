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

  Widget _carte(BuildContext context, Widget enfant) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: couleurs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: Color(0x22000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: enfant,
    );
  }

  Widget _resume(
    BuildContext context,
    AsyncSnapshot<List<EnregistrementMatch>> snapshot,
  ) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    if (snapshot.hasError) {
      return _carte(
        context,
        ListTile(
          leading: Icon(Icons.error_outline, color: couleurs.error),
          title: Text('Résumé indisponible'),
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting) {
      return _carte(
        context,
        ListTile(
          leading: Icon(Icons.hourglass_empty, color: couleurs.outline),
          title: Text('Chargement...'),
        ),
      );
    }

    final List<EnregistrementMatch> liste =
        snapshot.data ?? <EnregistrementMatch>[];

    if (liste.isEmpty) {
      return _carte(
        context,
        ListTile(
          leading: Icon(Icons.sports, color: couleurs.primary),
          title: Text('Aucun match enregistré'),
          subtitle: Text('Commence par créer un match'),
        ),
      );
    }

    final EnregistrementMatch dernier = liste.reduce(
      (EnregistrementMatch a, EnregistrementMatch b) =>
          a.date.isAfter(b.date) ? a : b,
    );

    return _carte(
      context,
      ListTile(
        leading: Icon(Icons.insights, color: couleurs.primary),
        title: Text(
          liste.length == 1
              ? '1 match enregistré'
              : '${liste.length} match enregistrés',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: couleurs.onSurface,
          ),
        ),
        subtitle: Text(
          'Dernier : ${dernier.sport.nom} le ${_date(dernier.date)}',
          style: TextStyle(fontSize: 12, color: couleurs.outline),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MatchsProvider provider = context.read<MatchsProvider>();
    final ColorScheme couleurs = Theme.of(context).colorScheme;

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
                padding: EdgeInsets.all(16),
                children: [
                  _resume(context, snapshot),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => onOnglet(1),
                    child: Text('Nouveau match'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: couleurs.primaryContainer,
                      foregroundColor: couleurs.onPrimaryContainer,
                    ),
                    onPressed: () => onOnglet(2),
                    child: Text('Historique'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: couleurs.primaryContainer,
                      foregroundColor: couleurs.onPrimaryContainer,
                    ),
                    onPressed: () => onOnglet(3),
                    child: Text('Classement'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: couleurs.primaryContainer,
                      foregroundColor: couleurs.onPrimaryContainer,
                    ),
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
