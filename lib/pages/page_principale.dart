import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/pages/page_accueil.dart';
import 'package:synthese_app_sport_yl/pages/page_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_creation.dart';
import 'package:synthese_app_sport_yl/pages/page_historique.dart';
import 'package:synthese_app_sport_yl/pages/page_parametres.dart';

class PagePrincipale extends StatefulWidget {
  const PagePrincipale({super.key});

  @override
  State<PagePrincipale> createState() => _PagePrincipaleState();
}

class _PagePrincipaleState extends State<PagePrincipale> {
  int _index = 0;

  void _allerA(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          PageAccueil(onOnglet: _allerA),
          PageCreation(),
          PageHistorique(),
          PageClassement(),
          PageParametres(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        onTap: _allerA,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Nouveau',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historique',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined),
            label: 'Classement',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Paramètres',
          ),
        ],
      ),
    );
  }
}
