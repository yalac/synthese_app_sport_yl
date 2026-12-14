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
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: couleurs.surface,
        borderRadius: BorderRadius.circular(18),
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
          Text(
            nom,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: couleurs.onSurface,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: plusActif ? couleurs.onSurface : couleurs.primary,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: moins,
                style: ElevatedButton.styleFrom(
                  backgroundColor: couleurs.primaryContainer,
                  foregroundColor: couleurs.onPrimaryContainer,
                  shape: const CircleBorder(),
                  fixedSize: const Size(58, 58),
                  padding: EdgeInsets.zero,
                ),
                child: Text('-1', style: TextStyle(fontSize: 16)),
              ),
              SizedBox(width: 18),
              ElevatedButton(
                onPressed: plusActif ? plus : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: couleurs.tertiary,
                  foregroundColor: couleurs.onTertiary,
                  shape: const CircleBorder(),
                  fixedSize: const Size(58, 58),
                  padding: EdgeInsets.zero,
                ),
                child: Text('+1', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
