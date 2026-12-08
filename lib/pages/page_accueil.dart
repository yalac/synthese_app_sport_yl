import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/pages/page_parametres.dart';

class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key, required this.onOnglet});

  final ValueChanged<int> onOnglet;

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
        ],
      ),
    );
  }
}
