import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';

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
        subtitle: Text('${match.sport.nom} - $dateText'),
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
