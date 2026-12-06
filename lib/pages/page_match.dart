import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tp3_app_sport_yl/models/configuration_match.dart';
import 'package:tp3_app_sport_yl/models/enregistrement_match.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.config.sport.nom)),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            Text(widget.config.nomEquipe(1)),
            Text('$_score1', style: TextStyle(fontSize: 45)),
            Text(widget.config.nomEquipe(1)),
            Text('$_score2', style: TextStyle(fontSize: 45)),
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
