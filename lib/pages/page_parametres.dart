import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:synthese_app_sport_yl/models/sport.dart';
import 'package:synthese_app_sport_yl/providers/preferences_provider.dart';

class PageParametres extends StatefulWidget {
  const PageParametres({super.key});

  @override
  State<PageParametres> createState() => _PageParametresState();
}

class _PageParametresState extends State<PageParametres> {
  final TextEditingController _pseudo = TextEditingController();
  String _sport = Sport.badminton.id;

  @override
  void initState() {
    super.initState();
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    _pseudo.text = prefs.pseudo;
    _sport = prefs.sport;
  }

  @override
  void dispose() {
    _pseudo.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    await prefs.setPseudo(_pseudo.text.trim());
    await prefs.setSport(_sport);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Préférence enregistrées')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Paramètres')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _pseudo,
              decoration: InputDecoration(
                labelText: 'Pseudo',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 15),

            DropdownButton<String>(
              value: _sport,
              isExpanded: true,
              items: Sport.listTousSports
                  .map(
                    (Sport sport) => DropdownMenuItem<String>(
                      value: sport.id,
                      child: Text(sport.nom),
                    ),
                  )
                  .toList(),
              onChanged: (String? valeur) {
                if (valeur != null) {
                  setState(() {
                    _sport = valeur;
                  });
                }
              },
            ),
            SizedBox(height: 25),
            ElevatedButton(onPressed: _enregistrer, child: Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}
