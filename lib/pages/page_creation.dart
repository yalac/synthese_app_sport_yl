import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/pages/page_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

class PageCreation extends StatefulWidget {
  const PageCreation({super.key});

  @override
  State<PageCreation> createState() => _PageCreationState();
}

class _PageCreationState extends State<PageCreation> {
  final TextEditingController _nom1 = TextEditingController();
  final TextEditingController _nom2 = TextEditingController();
  Sport _sport = Sport.listTousSports.first;

  @override
  void dispose() {
    _nom1.dispose();
    _nom2.dispose();
    super.dispose();
  }

  bool get _pret =>
      _nom1.text.trim().isNotEmpty && _nom2.text.trim().isNotEmpty;

  Future<void> _demarrer() async {
    final ConfigurationMatch config = ConfigurationMatch(
      sport: _sport,
      joueurs: [
        Joueur(nom: _nom1.text.trim(), equipe: 1),
        Joueur(nom: _nom2.text.trim(), equipe: 2),
      ],
    );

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
      body: Padding(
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

            TextField(
              controller: _nom1,
              decoration: InputDecoration(labelText: 'Equipe 1'),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: 15),

            TextField(
              controller: _nom2,
              decoration: InputDecoration(labelText: 'Equipe 2'),
              onChanged: (_) => setState(() {}),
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
