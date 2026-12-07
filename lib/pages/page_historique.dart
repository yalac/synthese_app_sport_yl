import 'package:material_ui/material_ui.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historique')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(children: []),
      ),
    );
  }
}
