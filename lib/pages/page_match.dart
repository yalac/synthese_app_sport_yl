import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/models/configuration_match.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/models/score_set.dart';
import 'package:synthese_app_sport_yl/widgets/chrono.dart';
import 'package:synthese_app_sport_yl/widgets/equipe.dart';

class PageMatch extends StatefulWidget {
  const PageMatch({super.key, required this.config});
  final ConfigurationMatch config;

  @override
  State<PageMatch> createState() => _PageMatchState();
}

class _PageMatchState extends State<PageMatch> {
  int _points1 = 0;
  int _points2 = 0;
  final List<ScoreSet> _sets = <ScoreSet>[];
  final DateTime _debut = DateTime.now();

  int get _sets1 => _sets.where((ScoreSet set) => set.equipeUneGagnante).length;
  int get _sets2 => _sets.length - _sets1;
  int get _cible => widget.config.sport.pointsPourGagner;

  bool get _setTermine =>
      (_points1 >= _cible || _points2 >= _cible) &&
      (_points1 - _points2).abs() >= 2;

  bool get _fini =>
      _sets1 >= widget.config.sport.setsPourGagner ||
      _sets2 >= widget.config.sport.setsPourGagner;

  void _terminer() {
    Navigator.pop(
      context,
      EnregistrementMatch(
        sport: widget.config.sport,
        duree: DateTime.now().difference(_debut).inSeconds,
        scoreEquipe1: _sets1,
        scoreEquipe2: _sets2,
        date: DateTime.now(),
        joueurs: widget.config.joueurs,
        sets: _sets,
      ),
    );
  }

  void _ajouter(int equipe, int points) {
    if (points > 0 && _setTermine) {
      return;
    }

    final int nouveau = (equipe == 1 ? _points1 : _points2) + points;

    if (nouveau < 0) {
      return;
    }

    setState(() {
      if (equipe == 1) {
        _points1 = nouveau;
      } else {
        _points2 = nouveau;
      }
    });
  }

  void _validerSet() {
    setState(() {
      _sets.add(ScoreSet(score1: _points1, score2: _points2));
      _points1 = 0;
      _points2 = 0;
    });

    if (_fini) {
      _terminer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.config.sport.nom),
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 15),
              child: Chrono(debut: _debut),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Set en $_cible points, 2 points d\'écart - '
              '${widget.config.sport.setsPourGagner} sets gagnants',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: couleurs.outline),
            ),
            SizedBox(height: 16),

            Equipe(
              nom: widget.config.nomEquipe(1),
              score: _points1,
              plus: () => _ajouter(1, 1),
              moins: () => _ajouter(1, -1),
              plusActif: !_setTermine,
            ),
            SizedBox(height: 22),

            Equipe(
              nom: widget.config.nomEquipe(2),
              score: _points2,
              plus: () => _ajouter(2, 1),
              moins: () => _ajouter(2, -1),
              plusActif: !_setTermine,
            ),
            SizedBox(height: 18),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: couleurs.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Sets : $_sets1 - $_sets2',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: couleurs.onPrimaryContainer,
                ),
              ),
            ),
            if (_sets.isNotEmpty) ...[
              SizedBox(height: 10),
              Text(
                _sets.map((ScoreSet set) => set.afficher).join(', '),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: couleurs.outline),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _setTermine ? _validerSet : null,
            child: Text('Valider le set'),
          ),
        ),
      ),
    );
  }
}
