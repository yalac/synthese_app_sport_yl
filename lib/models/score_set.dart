class ScoreSet {
  const ScoreSet({required this.score1, required this.score2});

  final int score1;
  final int score2;

  bool get equipeUneGagnante => score1 > score2;
  String get afficher => '$score1-$score2';

  static List<ScoreSet> decoder(String? texte) {
    if (texte == null || texte.isEmpty) {
      return <ScoreSet>[];
    }

    final List<ScoreSet> sets = <ScoreSet>[];
    for (final String morceau in texte.split(';')) {
      final List<String> parts = morceau.split('-');
      final int? un = int.tryParse(parts.first);
      final int? deux = parts.length == 2 ? int.tryParse(parts[1]) : null;
      if (un == null || deux == null) {
        continue;
      }
      sets.add(ScoreSet(score1: un, score2: deux));
    }
    return sets;
  }

  static String encoder(List<ScoreSet> sets) =>
      sets.map((ScoreSet set) => set.afficher).join(';');
}
