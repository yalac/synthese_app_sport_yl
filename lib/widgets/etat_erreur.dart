import 'package:material_ui/material_ui.dart';

class EtatErreur extends StatelessWidget {
  const EtatErreur({super.key, required this.onReessayer});

  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: couleurs.errorContainer,
            child: Icon(Icons.error_outline, size: 32, color: couleurs.error),
          ),
          SizedBox(height: 16),
          Text(
            'Impossible de charger les données',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: couleurs.onSurface),
          ),
          SizedBox(height: 16),
          ElevatedButton(onPressed: onReessayer, child: Text('Réessayer')),
        ],
      ),
    );
  }
}
