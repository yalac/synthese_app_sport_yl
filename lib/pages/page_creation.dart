import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:tp3_app_sport_yl/models/sport.dart';

class PageCreation extends StatefulWidget {
  const new({super.key});

  @override
  State<PageCreation> createState() => _PageCreationState();
}

class _PageCreationState extends State<PageCreation> {
  TextEditingController _nom1 = TextEditingController();
  TextEditingController _nom2 = TextEditingController();
  Sport _sport = Sport.listTousSports.first;

  @override
  void dispose() {
    _nom1.dispose();
    _nom2.dispose();
    super.dispose();
  }

  bool get _pret =>
      _nom1.text.trim().isNotEmpty && _nom2.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouveau match')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            DropdownButtonFormField<Sport>(
              initialValue: _sport,
              decoration: InputDecoration(labelText: 'Sport'),
              items: [
                for (final Sport sport in Sport.listTousSports)
                  DropdownMenuItem<Sport>(value: sport, child: Text(sport.nom)),
              ],
              onChanged: (Sport? sport) {
                if (sport != null) {
                  setState(() => _sport = sport);
                }
              },
            ),
            SizedBox(height: 15),

            TextField(
              controller: _nom1,
              decoration: InputDecoration(labelText: 'Equipe 1'),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: 15),

            TextField(
              controller: _nom2,
              decoration: InputDecoration(labelText: 'Equipe 2'),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}
