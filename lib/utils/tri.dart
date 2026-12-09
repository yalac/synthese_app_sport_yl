import 'package:synthese_app_sport_yl/models/enregistrement_match.dart';

enum TriHistorique { date, score }

List<EnregistrementMatch> trierMatchs(
  List<EnregistrementMatch> matchs,
  TriHistorique tri,
) {
  final List<EnregistrementMatch> copies = List<EnregistrementMatch>.of(matchs);

  int cle(EnregistrementMatch match) {
    return switch (tri) {
      TriHistorique.date => match.date.millisecondsSinceEpoch,
      TriHistorique.score => match.scoreEquipe1 + match.scoreEquipe2,
    };
  }

  copies.sort((EnregistrementMatch a, EnregistrementMatch b) {
    return cle(b).compareTo(cle(a));
  });

  return copies;
}
