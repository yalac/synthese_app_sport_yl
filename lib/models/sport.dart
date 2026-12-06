class Sport {
  const Sport({required this.id, required this.nom});

  // Caractéristique des sports
  final String id;
  final String nom;

  // Liste des sports
  static const Sport tennis = Sport(id: 'tennis', nom: 'Tennis');
  static const Sport badminton = Sport(id: 'badminton', nom: 'Badminton');
  static const Sport squash = Sport(id: 'squash', nom: 'Squash');
  static const Sport padel = Sport(id: 'padel', nom: 'Padel');
  static const Sport pingPong = Sport(id: 'ping-pong', nom: 'Ping-Pong');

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
