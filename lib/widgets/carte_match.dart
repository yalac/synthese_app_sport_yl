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
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    final date = match.date;
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final dateText = '$jour/$mois/${date.year}';

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      color: couleurs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: Color(0x22000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onOuvrir,
        title: Text(
          '${match.nomEquipe(1)} ${match.scoreEquipe1} - '
          '${match.scoreEquipe2} ${match.nomEquipe(2)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: couleurs.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${match.sport.nom} - $dateText - ${formaterDuree(match.duree)}',
              style: TextStyle(fontSize: 12, color: couleurs.outline),
            ),
            if (match.commentaire.isNotEmpty)
              Text(
                match.commentaire,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: couleurs.outline),
              ),
          ],
        ),
        trailing: onSupprimer == null
            ? null
            : IconButton(
                icon: Icon(Icons.delete_outline),
                color: couleurs.outline,
                tooltip: 'Supprimer',
                onPressed: onSupprimer,
              ),
      ),
    );
  }
}
