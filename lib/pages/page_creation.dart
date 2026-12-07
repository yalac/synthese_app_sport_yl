import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:tp3_app_sport_yl/models/configuration_match.dart';
import 'package:tp3_app_sport_yl/models/enregistrement_match.dart';
import 'package:tp3_app_sport_yl/models/joueur.dart';
import 'package:tp3_app_sport_yl/models/sport.dart';
import 'package:tp3_app_sport_yl/pages/page_match.dart';

class PageCreation extends StatefulWidget {
  const new({super.key});

  @override
  State<PageCreation> createState() => _PageCreationState();
}

class _PageCreationState extends State<PageCreation> {
  TextEditingController _nom1 = TextEditingController();
  TextEditingController _nom2 = TextEditingController();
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

    await Navigator.push<EnregistrementMatch>(
      context,
      MaterialPageRoute<EnregistrementMatch>(
        builder: (context) => PageMatch(config: config),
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
