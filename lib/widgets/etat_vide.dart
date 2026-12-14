import 'package:material_ui/material_ui.dart';

class EtatVide extends StatelessWidget {
  const EtatVide({super.key, required this.message, this.icone = Icons.inbox});

  final String message;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final ColorScheme couleurs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: couleurs.primaryContainer,
              child: Icon(icone, size: 32, color: couleurs.primary),
            ),
            SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: couleurs.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
