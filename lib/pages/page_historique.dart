import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tp3_app_sport_yl/models/enregistrement_match.dart';
import 'package:tp3_app_sport_yl/providers/matchs_provider.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _PageHistoriqueState();
}

class _PageHistoriqueState extends State<PageHistorique> {
  late Future<List<EnregistrementMatch>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = context.read<MatchsProvider>().matchs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historique')),
      body: FutureBuilder<List<EnregistrementMatch>>(
        future: _futur,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EnregistrementMatch>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              return Center(
                child: Text('${snapshot.data?.length ?? 0} match en base'),
              );
            },
      ),
    );
  }
}
