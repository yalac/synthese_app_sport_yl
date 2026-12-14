import 'package:material_ui/material_ui.dart';

class Equipe extends StatelessWidget {
  const Equipe({
    super.key,
    required this.nom,
    required this.score,
    required this.plus,
    required this.moins,
    this.plusActif = true,
  });

  final String nom;
  final int score;
  final VoidCallback plus;
  final VoidCallback moins;
  final bool plusActif;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(nom, style: TextStyle(fontSize: 20)),
        Text('$score', style: TextStyle(fontSize: 45)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(onPressed: moins, child: Text('-1')),
            SizedBox(width: 15),
            ElevatedButton(
              onPressed: plusActif ? plus : null,
              child: Text('+1'),
            ),
          ],
        ),
      ],
    );
  }
}
