import 'dart:async';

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

  List<String> _noms = <String>[];
  final TextEditingController _nouveauNom = TextEditingController();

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
    final JoueursProvider joueurs = context.read<JoueursProvider>();
    final String pseudo = context.read<PreferencesProvider>().pseudo.trim();
    final List<String> noms = await joueurs.joueurs;
    if (!mounted) {
      return;
    }
    setState(() {
      _noms = <String>{...noms, if (pseudo.isNotEmpty) pseudo}.toList()..sort();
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
      _noms = <String>{..._noms, nom}.toList()..sort();
      if (_equipe1 == null) {
        _equipe1 = nom;
      } else if (_equipe2 == null) {
        _equipe2 = nom;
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
    final List<EnregistrementMatch> avant = await provider.matchs;
    final Set<int> idsConnus = <int>{
      for (final EnregistrementMatch enregistre in avant)
        if (enregistre.id != null) enregistre.id!,
    };

    await provider.ajouter(match);
    if (!mounted) {
      return;
    }

    final List<EnregistrementMatch> apres = await provider.matchs;
    if (!mounted) {
      return;
    }

    int? id;
    for (final EnregistrementMatch enregistre in apres) {
      if (enregistre.id != null && !idsConnus.contains(enregistre.id)) {
        id = enregistre.id;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Match enregistré : ${match.scoreEquipe1} - ${match.scoreEquipe2}',
        ),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            if (id != null) {
              provider.supprimerUn(id);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouveau match')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            DropdownButtonFormField<Sport>(
              initialValue: _sport,
              decoration: InputDecoration(labelText: 'Sport'),
              items: [
                for (final Sport sport in Sport.listTousSports)
                  DropdownMenuItem<Sport>(value: sport, child: Text(sport.nom)),
              ],
              onChanged: (Sport? sport) {
                if (sport != null) {
                  setState(() => _sport = sport);
                }
              },
            ),
            SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: _equipe1,
              decoration: InputDecoration(labelText: 'Equipe 1'),
              items: [
                for (final String nom in _noms)
                  DropdownMenuItem<String>(value: nom, child: Text(nom)),
              ],
              onChanged: (String? nom) => setState(() => _equipe1 = nom),
            ),
            SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: _equipe2,
              decoration: InputDecoration(labelText: 'Equipe 2'),
              items: [
                for (final String nom in _noms)
                  DropdownMenuItem<String>(value: nom, child: Text(nom)),
              ],
              onChanged: (String? nom) => setState(() => _equipe2 = nom),
            ),
            SizedBox(height: 15),

            TextButton.icon(
              onPressed: _nouveauJoueur,
              icon: Icon(Icons.person_add_alt_outlined),
              label: Text('Nouveau joueur'),
            ),
            SizedBox(height: 25),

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
