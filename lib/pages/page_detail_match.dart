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
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    final String vainqueur = match.equipeUneGagne
        ? match.nomEquipe(1)
        : match.nomEquipe(2);

    return Scaffold(
      appBar: AppBar(title: Text('Détail du match')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text(
            '${match.sport.nom} - ${_date(match.date)}',
            style: TextStyle(fontSize: 12, color: couleurs.outline),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(vertical: 18, horizontal: 18),
            decoration: BoxDecoration(
              color: couleurs.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    match.nomEquipe(1),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: couleurs.onPrimaryContainer,
                    ),
                  ),
                ),
                Text(
                  '${match.scoreEquipe1} - ${match.scoreEquipe2}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: couleurs.onPrimaryContainer,
                  ),
                ),
                Expanded(
                  child: Text(
                    match.nomEquipe(2),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: couleurs.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),

          if (match.sets.isNotEmpty)
            Text(
              'Sets : ${match.setsAfficher}',
              style: TextStyle(fontSize: 13, color: couleurs.onSurface),
            ),
          Text(
            '$vainqueur remporte le match',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: couleurs.primary,
            ),
          ),
          if (match.duree > 0)
            Text(
              'Durée : ${formaterDuree(match.duree)}',
              style: TextStyle(fontSize: 13, color: couleurs.outline),
            ),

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
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: couleurs.outline,
              ),
            ),

            for (final Joueur joueur in match.joueurs.where(
              (Joueur joueur) => joueur.equipe == equipe,
            ))
              ListTile(
                dense: true,
                leading: Icon(Icons.person_outlined, color: couleurs.primary),
                title: Text(joueur.nom),
              ),
            SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
