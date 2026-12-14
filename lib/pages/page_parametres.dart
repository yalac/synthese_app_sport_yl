import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class PageParametres extends StatefulWidget {
  const PageParametres({super.key});

  @override
  State<PageParametres> createState() => _PageParametresState();
}

class _PageParametresState extends State<PageParametres> {
  final TextEditingController _pseudo = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _sport = Sport.badminton.id;
  String _theme = 'systeme';

  @override
  void initState() {
    super.initState();
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    _pseudo.text = prefs.pseudo;
    _sport = prefs.sport;
    _theme = prefs.theme;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await prefs.charger();
      if (!mounted) {
        return;
      }
      setState(() {
        _sport = prefs.sport;
        _theme = prefs.theme;
      });
    });
  }

  @override
  void dispose() {
    _pseudo.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texte),
          duration: Duration(seconds: 3),
          showCloseIcon: true,
        ),
      );
  }

  Future<void> _enregistrer() async {
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    final JoueursProvider joueurs = context.read<JoueursProvider>();
    final String ancien = prefs.pseudo.trim();
    final String nouveau = _pseudo.text.trim();

    await prefs.setPseudo(nouveau);
    await prefs.setSport(_sport);

    if (ancien.isNotEmpty && ancien != nouveau) {
      await joueurs.supprimer(ancien);
    }
    if (nouveau.isNotEmpty) {
      await joueurs.ajouter(nouveau);
    }

    if (!mounted) {
      return;
    }

    _message('Préférences enregistrées');
  }

  Future<void> _supprimerTous() async {
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Supprimer tous les matchs ?'),
        content: Text(
          'Cette action est définitive : l\'historique et le classement '
          'repartiront de zéro. La liste des joueurs est conservée',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    final MatchsProvider provider = context.read<MatchsProvider>();
    await provider.supprimerTous();
    if (!mounted) {
      return;
    }

    _message('Matchs supprimés');
  }

  Future<void> _viderJoueurs() async {
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Vider la liste des joueurs ?'),
        content: Text(
          'Les noms ajoutés et ton pseudo sont effacés. Les joueurs de '
          'l\'historique restent visibles. Supprime les matchs pour tout effacer',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Vider'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    final JoueursProvider joueurs = context.read<JoueursProvider>();
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    await joueurs.supprimerTous();
    await prefs.setPseudo('');
    if (!mounted) {
      return;
    }

    _pseudo.clear();
    _message('Liste des joueurs vidée, ton nom sera redemandé');
  }

  Future<void> _effacerNom() async {
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Effacer ton nom ?'),
        content: Text('Le nom sera redemandé au prochain démarrage'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Effacer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    final JoueursProvider joueurs = context.read<JoueursProvider>();
    final String nom = prefs.pseudo.trim();

    await prefs.setPseudo('');
    if (nom.isNotEmpty) {
      await joueurs.supprimer(nom);
    }
    if (!mounted) {
      return;
    }

    _pseudo.clear();
    _message('Nom effacé, relance l\'application');
  }

  Widget _etiquette(BuildContext context, String texte) {
    return Padding(
      padding: EdgeInsets.only(left: 2, bottom: 6),
      child: Text(
        texte,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }

  Widget _titreSection(BuildContext context, String texte) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        texte,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _liste(BuildContext context, Widget enfant) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: couleurs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleurs.outline),
      ),
      child: enfant,
    );
  }

  Widget _actionDangereuse(
    BuildContext context, {
    required IconData icone,
    required String libelle,
    required VoidCallback onTap,
  }) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icone, color: couleurs.error),
      title: Text(
        libelle,
        style: TextStyle(fontSize: 14, color: couleurs.error),
      ),
      trailing: Icon(Icons.chevron_right, color: couleurs.outline),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final PreferencesProvider prefs = context.watch<PreferencesProvider>();
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    if (!_focus.hasFocus && _pseudo.text != prefs.pseudo) {
      _pseudo.text = prefs.pseudo;
    }

    return Scaffold(
      appBar: AppBar(title: Text('Paramètres')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _titreSection(context, 'Profil'),
          TextField(
            controller: _pseudo,
            focusNode: _focus,
            decoration: InputDecoration(labelText: 'Pseudo'),
          ),
          SizedBox(height: 16),

          _etiquette(context, 'Sport par défaut'),
          _liste(
            context,
            DropdownButton<String>(
              value: _sport,
              isExpanded: true,
              underline: SizedBox.shrink(),
              items: Sport.listTousSports
                  .map(
                    (Sport sport) => DropdownMenuItem<String>(
                      value: sport.id,
                      child: Text(sport.nom),
                    ),
                  )
                  .toList(),
              onChanged: (String? valeur) {
                if (valeur != null) {
                  setState(() {
                    _sport = valeur;
                  });
                }
              },
            ),
          ),

          SizedBox(height: 26),
          _titreSection(context, 'Affichage'),
          _etiquette(context, 'Apparence'),
          _liste(
            context,
            DropdownButton<String>(
              value: _theme,
              isExpanded: true,
              underline: SizedBox.shrink(),
              items: [
                DropdownMenuItem<String>(
                  value: 'systeme',
                  child: Text('Thème du système'),
                ),
                DropdownMenuItem<String>(
                  value: 'clair',
                  child: Text('Thème clair'),
                ),
                DropdownMenuItem<String>(
                  value: 'sombre',
                  child: Text('Thème sombre'),
                ),
              ],
              onChanged: (String? valeur) {
                if (valeur != null) {
                  setState(() {
                    _theme = valeur;
                  });
                  context.read<PreferencesProvider>().setTheme(valeur);
                }
              },
            ),
          ),

          SizedBox(height: 24),
          ElevatedButton(onPressed: _enregistrer, child: Text('Enregistrer')),

          Divider(height: 40),
          Text(
            'Zone dangereuse',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: couleurs.error,
            ),
          ),
          SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1F3A2070),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: couleurs.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _actionDangereuse(
                    context,
                    icone: Icons.delete_forever_outlined,
                    libelle: 'Supprimer tous les matchs',
                    onTap: _supprimerTous,
                  ),
                  Divider(height: 1),
                  _actionDangereuse(
                    context,
                    icone: Icons.group_remove_outlined,
                    libelle: 'Vider la liste des joueurs',
                    onTap: _viderJoueurs,
                  ),
                  Divider(height: 1),
                  _actionDangereuse(
                    context,
                    icone: Icons.person_off_outlined,
                    libelle: 'Effacer mon nom',
                    onTap: _effacerNom,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
