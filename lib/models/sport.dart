class Sport {
  const Sport({required this.id, required this.nom, this.setsPourGagner = 2});

  // Caractéristique des sports
  final String id;
  final String nom;
  final int setsPourGagner;

  // Liste des sports
  static const Sport tennis = Sport(
    id: 'tennis',
    nom: 'Tennis',
    setsPourGagner: 2,
  );
  static const Sport badminton = Sport(
    id: 'badminton',
    nom: 'Badminton',
    setsPourGagner: 2,
  );
  static const Sport squash = Sport(
    id: 'squash',
    nom: 'Squash',
    setsPourGagner: 3,
  );
  static const Sport padel = Sport(
    id: 'padel',
    nom: 'Padel',
    setsPourGagner: 2,
  );
  static const Sport pingPong = Sport(
    id: 'ping-pong',
    nom: 'Ping-Pong',
    setsPourGagner: 3,
  );

  // Liste de tous les sports
  static const List<Sport> listTousSports = [
    tennis,
    badminton,
    squash,
    padel,
    pingPong,
  ];

  static Sport? sportParId(String id) {
    for (final Sport sport in listTousSports) {
      if (sport.id == id) {
        return sport;
      }
    }
    return null;
  }
}
