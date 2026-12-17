import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_match.dart';
import 'package:synthese_app_sport_yl/providers/joueurs_provider.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class PageCreation extends StatefulWidget {
  const PageCreation({super.key});

  @override
  State<PageCreation> createState() => _PageCreationState();
}

class _PageCreationState extends State<PageCreation> {
  String? _equipe1;
  String? _equipe2;
  Sport _sport = Sport.listTousSports.first;
  bool _sportModifie = false;

  List<String> _noms = <String>[];
  final Set<String> _ajoutes = <String>{};
  final TextEditingController _nouveauNom = TextEditingController();

  bool _chargement = false;
  String _pseudoCharge = '';

  @override
  void dispose() {
    _nouveauNom.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _chargerJoueurs();
  }

  bool get _pret => _equipe1 != null && _equipe2 != null;

  Future<void> _chargerJoueurs() async {
    if (_chargement) {
      return;
    }
    _chargement = true;

    final JoueursProvider joueurs = context.read<JoueursProvider>();
    final String pseudo = context.read<PreferencesProvider>().pseudo.trim();
    final List<String> noms = await joueurs.joueurs;

    _chargement = false;
    if (!mounted) {
      return;
    }

    final List<String> fusion = <String>{
      ...noms,
      ..._ajoutes,
      if (pseudo.isNotEmpty) pseudo,
    }.toList()..sort();

    final bool identique =
        fusion.join('|') == _noms.join('|') && pseudo == _pseudoCharge;
    if (identique) {
      return;
    }

    setState(() {
      _noms = fusion;
      _pseudoCharge = pseudo;
      _equipe1 ??= pseudo.isEmpty ? null : pseudo;
    });
  }

  Future<void> _nouveauJoueur() async {
    _nouveauNom.clear();
    final String? nom = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Nouveau joueur'),
        content: TextField(
          controller: _nouveauNom,
          autofocus: true,
          decoration: InputDecoration(labelText: 'Nom'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _nouveauNom.text.trim()),
            child: Text('Ajouter'),
          ),
        ],
      ),
    );
    if (nom == null || nom.isEmpty || !mounted) {
      return;
    }

    final JoueursProvider joueurs = context.read<JoueursProvider>();
    await joueurs.ajouter(nom);
    if (!mounted) {
      return;
    }
    setState(() {
      _ajoutes.add(nom);
      _noms = <String>{..._noms, nom}.toList()..sort();
      final bool equipe1Vide = _equipe1 == null;
      _equipe1 ??= nom;
      if (!equipe1Vide) {
        _equipe2 ??= nom;
      }
    });
  }

  Future<void> _demarrer() async {
    final ConfigurationMatch config = ConfigurationMatch(
      sport: _sport,
      joueurs: [
        Joueur(nom: _equipe1!, equipe: 1),
        Joueur(nom: _equipe2!, equipe: 2),
      ],
    );

    final JoueursProvider joueurs = context.read<JoueursProvider>();
    await joueurs.ajouter(_equipe1!);
    await joueurs.ajouter(_equipe2!);
    if (!mounted) {
      return;
    }
    _ajoutes.addAll(<String>[_equipe1!, _equipe2!]);

    final EnregistrementMatch? match =
        await Navigator.push<EnregistrementMatch>(
          context,
          MaterialPageRoute<EnregistrementMatch>(
            builder: (context) => PageMatch(config: config),
          ),
        );
    if (match == null) {
      return;
    }
    await _enregistrer(match);
  }

  Future<void> _enregistrer(EnregistrementMatch match) async {
    final MatchsProvider provider = context.read<MatchsProvider>();
    final int id = await provider.ajouter(match);
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Match enregistré : ${match.scoreEquipe1} - ${match.scoreEquipe2}',
          ),
          duration: Duration(seconds: 3),
          showCloseIcon: true,
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => provider.supprimerUn(id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final PreferencesProvider prefs = context.watch<PreferencesProvider>();
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    WidgetsBinding.instance.addPostFrameCallback((_) => _chargerJoueurs());

    if (!_sportModifie) {
      final int index = Sport.listTousSports.indexWhere(
        (Sport sport) => sport.id == prefs.sport,
      );
      _sport = Sport.listTousSports[index < 0 ? 0 : index];
    }

    return Scaffold(
      appBar: AppBar(title: Text('Nouveau match')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: couleurs.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  DropdownButtonFormField<Sport>(
                    initialValue: _sport,
                    decoration: InputDecoration(labelText: 'Sport'),
                    items: [
                      for (final Sport sport in Sport.listTousSports)
                        DropdownMenuItem<Sport>(
                          value: sport,
                          child: Text(sport.nom),
                        ),
                    ],
                    onChanged: (Sport? sport) {
                      if (sport != null) {
                        setState(() {
                          _sport = sport;
                          _sportModifie = true;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _equipe1,
                    decoration: InputDecoration(labelText: 'Equipe 1'),
                    items: [
                      for (final String nom in _noms)
                        DropdownMenuItem<String>(value: nom, child: Text(nom)),
                    ],
                    onChanged: (String? nom) => setState(() => _equipe1 = nom),
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _equipe2,
                    decoration: InputDecoration(labelText: 'Equipe 2'),
                    items: [
                      for (final String nom in _noms)
                        DropdownMenuItem<String>(value: nom, child: Text(nom)),
                    ],
                    onChanged: (String? nom) => setState(() => _equipe2 = nom),
                  ),
                  SizedBox(height: 8),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton.icon(
                      onPressed: _nouveauJoueur,
                      icon: Icon(Icons.person_add_alt_outlined),
                      label: Text('Nouveau joueur'),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _pret ? _demarrer : null,
              child: Text('Démarrer'),
            ),
          ],
        ),
      ),
    );
  }
}
