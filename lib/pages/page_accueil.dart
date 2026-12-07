import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/pages/page_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_creation.dart';
import 'package:synthese_app_sport_yl/pages/page_historique.dart';
import 'package:synthese_app_sport_yl/pages/page_parametres.dart';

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
                MaterialPageRoute(builder: (context) => PageCreation()),
              );
            },
            child: Text('Nouveau match'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageHistorique()),
              );
            },
            child: Text('Historique'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageClassement()),
              );
            },
            child: Text('Classement'),
          ),
        ],
      ),
    );
  }
}
