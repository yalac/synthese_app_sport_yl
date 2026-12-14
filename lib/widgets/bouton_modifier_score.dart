import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

class BoutonModifierScore extends StatelessWidget {
  const BoutonModifierScore({
    super.key,
    required this.match,
    required this.onModifie,
  });

  final EnregistrementMatch match;
  final ValueChanged<EnregistrementMatch> onModifie;

  Future<void> _ouvrir(BuildContext context) async {
    final MatchsProvider provider = context.read<MatchsProvider>();
    final EnregistrementMatch? nouveau = await showDialog<EnregistrementMatch>(
      context: context,
      builder: (BuildContext context) => _DialogueScore(match: match),
    );
    if (nouveau == null) {
      return;
    }

    await provider.modifierMatch(nouveau);
    if (!context.mounted) {
      return;
    }

    onModifie(nouveau);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Score modifié'),
          duration: Duration(seconds: 3),
          showCloseIcon: true,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _ouvrir(context),
      icon: Icon(Icons.edit_outlined),
      label: Text('Modifier le score'),
    );
  }
}

class _DialogueScore extends StatefulWidget {
  const _DialogueScore({required this.match});

  final EnregistrementMatch match;

  @override
  State<_DialogueScore> createState() => _DialogueScoreState();
}

class _DialogueScoreState extends State<_DialogueScore> {
  late final TextEditingController _score1;
  late final TextEditingController _score2;
  bool _erreur = false;

  @override
  void initState() {
    super.initState();
    _score1 = TextEditingController(text: '${widget.match.scoreEquipe1}');
    _score2 = TextEditingController(text: '${widget.match.scoreEquipe2}');
  }

  @override
  void dispose() {
    _score1.dispose();
    _score2.dispose();
    super.dispose();
  }

  void _valider() {
    final int? score1 = int.tryParse(_score1.text.trim());
    final int? score2 = int.tryParse(_score2.text.trim());
    if (score1 == null || score2 == null) {
      setState(() => _erreur = true);
      return;
    }

    Navigator.pop(
      context,
      widget.match.copyWith(scoreEquipe1: score1, scoreEquipe2: score2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Modifier le score'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _score1,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: widget.match.nomEquipe(1),
              errorText: _erreur ? 'Nombre entier attendu' : null,
            ),
          ),
          SizedBox(height: 10),

          TextField(
            controller: _score2,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: widget.match.nomEquipe(2)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler'),
        ),
        TextButton(onPressed: _valider, child: Text('Enregistrer')),
      ],
    );
  }
}
