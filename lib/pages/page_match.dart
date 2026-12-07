import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/widgets/equipe.dart';

class PageMatch extends StatefulWidget {
  const PageMatch({super.key, required this.config});
  final ConfigurationMatch config;

  @override
  State<PageMatch> createState() => _PageMatchState();
}

class _PageMatchState extends State<PageMatch> {
  int _score1 = 0;
  int _score2 = 0;

  void _terminer() {
    Navigator.pop(
      context,
      EnregistrementMatch(
        sport: widget.config.sport,
        scoreEquipe1: _score1,
        scoreEquipe2: _score2,
        date: DateTime.now(),
        joueurs: widget.config.joueurs,
      ),
    );
  }

  void _ajouter(int equipe, int points) {
    final int nouveau = (equipe == 1 ? _score1 : _score2) + points;

    if (nouveau < 0) {
      return;
    }

    setState(() {
      if (equipe == 1) {
        _score1 = nouveau;
      } else {
        _score2 = nouveau;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.config.sport.nom)),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            Equipe(
              nom: widget.config.nomEquipe(1),
              score: _score1,
              plus: () => _ajouter(1, 1),
              moins: () => _ajouter(1, -1),
            ),
            SizedBox(height: 25),
            Equipe(
              nom: widget.config.nomEquipe(2),
              score: _score2,
              plus: () => _ajouter(2, 1),
              moins: () => _ajouter(2, -1),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(15),
        child: ElevatedButton(
          onPressed: _score1 == _score2 ? null : _terminer,
          child: Text('Terminer'),
        ),
      ),
    );
  }
}
