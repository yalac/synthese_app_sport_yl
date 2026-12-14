import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/pages/page_accueil.dart';
import 'package:synthese_app_sport_yl/pages/page_classement.dart';
import 'package:synthese_app_sport_yl/pages/page_creation.dart';
import 'package:synthese_app_sport_yl/pages/page_historique.dart';
import 'package:synthese_app_sport_yl/pages/page_liste_joueurs.dart';
import 'package:synthese_app_sport_yl/pages/page_parametres.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class PagePrincipale extends StatefulWidget {
  const PagePrincipale({super.key});

  @override
  State<PagePrincipale> createState() => _PagePrincipaleState();
}

class _PagePrincipaleState extends State<PagePrincipale> {
  int _index = 0;
  final TextEditingController _nom = TextEditingController();

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _demanderNom());
  }

  Future<void> _demanderNom() async {
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    await prefs.charger();
    if (prefs.pseudo.trim().isNotEmpty || !mounted) {
      return;
    }

    _nom.clear();
    final String? nom = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Bienvenue'),
        content: TextField(
          controller: _nom,
          autofocus: true,
          decoration: InputDecoration(labelText: 'Ton nom'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Plus tard'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _nom.text.trim()),
            child: Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (nom == null || nom.isEmpty || !mounted) {
      return;
    }

    await prefs.setPseudo(nom);
    if (!mounted) {
      return;
    }
    await context.read<JoueursProvider>().ajouter(nom);
  }

  void _allerA(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          PageAccueil(onOnglet: _allerA),
          PageCreation(),
          PageHistorique(),
          PageClassement(),
          PageListeJoueurs(),
          PageParametres(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        backgroundColor: couleurs.surface,
        selectedItemColor: couleurs.primary,
        unselectedItemColor: couleurs.outline,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 8,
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
            icon: Icon(Icons.people_outline),
            label: 'Joueurs',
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
