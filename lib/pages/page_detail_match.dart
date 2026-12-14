import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/utils/format.dart';
import 'package:synthese_app_sport_yl/widgets/bouton_modifier_score.dart';
import 'package:synthese_app_sport_yl/widgets/champ_commentaire.dart';

class PageDetailMatch extends StatefulWidget {
  const PageDetailMatch({super.key, required this.match});

  final EnregistrementMatch match;

  @override
  State<PageDetailMatch> createState() => _PageDetailMatchState();
}

class _PageDetailMatchState extends State<PageDetailMatch> {
  late EnregistrementMatch _match = widget.match;
  EnregistrementMatch get match => _match;

  String _date(DateTime date) {
    final String jour = date.day.toString().padLeft(2, '0');
    final String mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final String vainqueur = match.equipeUneGagne
        ? match.nomEquipe(1)
        : match.nomEquipe(2);

    return Scaffold(
      appBar: AppBar(title: Text('Détail du match')),
      body: ListView(
        padding: EdgeInsets.all(15),
        children: [
          Text('${match.sport.nom} - ${_date(match.date)}'),
          SizedBox(height: 10),
          Text('${match.nomEquipe(1)} - ${match.scoreEquipe1}'),
          Text(
            '${match.scoreEquipe2} - ${match.nomEquipe(2)}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 10),

          if (match.sets.isNotEmpty) Text('Sets : ${match.setsAfficher}'),
          Text('$vainqueur remporte le match'),
          if (match.duree > 0) Text('Durée : ${formaterDuree(match.duree)}'),

          BoutonModifierScore(
            match: match,
            onModifie: (EnregistrementMatch nouveau) {
              setState(() => _match = nouveau);
            },
          ),
          Divider(height: 25),

          ChampCommentaire(match: match),
          SizedBox(height: 15),

          for (int equipe = 1; equipe <= 2; equipe++) ...[
            Text(
              match.nomEquipe(equipe),
              style: Theme.of(context).textTheme.titleMedium,
            ),

            for (final Joueur joueur in match.joueurs.where(
              (Joueur joueur) => joueur.equipe == equipe,
            ))
              ListTile(
                dense: true,
                leading: Icon(Icons.person_outlined),
                title: Text(joueur.nom),
              ),
            SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
