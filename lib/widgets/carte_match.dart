import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/utils/format.dart';

class CarteMatch extends StatelessWidget {
  const CarteMatch({
    super.key,
    required this.match,
    this.onSupprimer,
    this.onOuvrir,
  });

  final EnregistrementMatch match;
  final VoidCallback? onSupprimer;
  final VoidCallback? onOuvrir;

  @override
  Widget build(BuildContext context) {
    final date = match.date;
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final dateText = '$jour/$mois/${date.year}';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: onOuvrir,
        title: Text(
          '${match.nomEquipe(1)} ${match.scoreEquipe1} - '
          '${match.scoreEquipe2} ${match.nomEquipe(2)}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${match.sport.nom} - $dateText - ${formaterDuree(match.duree)}',
            ),
            if (match.commentaire.isNotEmpty)
              Text(
                match.commentaire,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: onSupprimer == null
            ? null
            : IconButton(
                icon: Icon(Icons.delete_outline),
                tooltip: 'Supprimer',
                onPressed: onSupprimer,
              ),
      ),
    );
  }
}
