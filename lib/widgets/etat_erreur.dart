import 'package:material_ui/material_ui.dart';

class EtatErreur extends StatelessWidget {
  const EtatErreur({super.key, required this.onReessayer});

  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 45,
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: 15),
          Text('Impossible de charger les données'),
          SizedBox(height: 15),
          ElevatedButton(onPressed: onReessayer, child: Text('Réessayer')),
        ],
      ),
    );
  }
}
