class LigneClassement {
  const LigneClassement({
    required this.nom,
    required this.nombreVictoires,
    required this.nombreMatchJouer,
  });

  final String nom;
  final int nombreVictoires;
  final int nombreMatchJouer;

  int get defaites => nombreMatchJouer - nombreVictoires;

  int get pourcentageVictoire {
    if (nombreMatchJouer == 0) {
      return 0;
    }

    return (nombreVictoires * 100 / nombreMatchJouer).round();
  }
}
