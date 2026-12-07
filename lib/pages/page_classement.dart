import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tp3_app_sport_yl/models/enregistrement_match.dart';
import 'package:tp3_app_sport_yl/models/ligne_classement.dart';
import 'package:tp3_app_sport_yl/providers/matchs_provider.dart';
import 'package:tp3_app_sport_yl/utils/classement.dart';

class PageClassement extends StatefulWidget {
  const PageClassement({super.key});

  @override
  State<PageClassement> createState() => _PageClassementState();
}

class _PageClassementState extends State<PageClassement> {
  late Future<List<EnregistrementMatch>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = context.read<MatchsProvider>().matchs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Classement')),
      body: FutureBuilder(
        future: _futur,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<List<EnregistrementMatch>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              final List<EnregistrementMatch> liste =
                  snapshot.data ?? <EnregistrementMatch>[];

              final List<LigneClassement> lignes = calculerClassement(liste);

              return ListView.builder(
                itemCount: lignes.length,
                itemBuilder: (BuildContext context, int i) {
                  final LigneClassement l = lignes[i];
                  return Text(
                    '${i + 1}. ${l.nom} : ${l.nombreVictoires} V / ${l.matchJouer} J',
                  );
                },
              );
            },
      ),
    );
  }
}
