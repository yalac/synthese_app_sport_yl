class LigneClassement {
  const LigneClassement({
    required this.nom,
    required this.nombreVictoires,
    required this.matchJouer,
  });

  final String nom;
  final int nombreVictoires;
  final int matchJouer;

  int get defaites => matchJouer - nombreVictoires;

  int get pourcentageVictoire {
    if (matchJouer == 0) {
      return 0;
    }

    return (nombreVictoires * 100 / matchJouer).round();
  }
}
