import 'package:material_ui/material_ui.dart';
import 'package:tp3_app_sport_yl/models/configuration_match.dart';
import 'package:tp3_app_sport_yl/models/joueur.dart';
import 'package:tp3_app_sport_yl/models/sport.dart';
import 'package:tp3_app_sport_yl/pages/page_match.dart';
import 'package:tp3_app_sport_yl/pages/page_parametres.dart';

class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Accueil')),
      body: ListView(
        children: [
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageParametres()),
              );
            },
            child: Text('Paramètres'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PageMatch(
                    config: ConfigurationMatch(
                      sport: Sport.listTousSports.first,
                      joueurs: [
                        Joueur(nom: 'Jean', equipe: 1),
                        Joueur(nom: 'Jacque', equipe: 2),
                      ],
                    ),
                  ),
                ),
              );
            },
            child: Text('Match démo'),
          ),
        ],
      ),
    );
  }
}
