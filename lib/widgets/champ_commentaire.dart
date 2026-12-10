import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';
import 'package:synthese_app_sport_yl/providers/matchs_provider.dart';

class ChampCommentaire extends StatefulWidget {
  const ChampCommentaire({super.key, required this.match});

  final EnregistrementMatch match;

  @override
  State<ChampCommentaire> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<ChampCommentaire> {
  late final TextEditingController _controleur;

  @override
  void initState() {
    super.initState();
    _controleur = TextEditingController(text: widget.match.commentaire);
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final MatchsProvider provider = context.read<MatchsProvider>();
    await provider.modifierMatch(
      widget.match.copyWith(commentaire: _controleur.text.trim()),
    );
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Commentaire enregistré')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controleur,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Commentaire',
            border: OutlineInputBorder(),
          ),
        ),
        SizedBox(height: 10),
        ElevatedButton(
          onPressed: _enregistrer,
          child: Text('Enregistrer le commentaire'),
        ),
      ],
    );
  }
}
