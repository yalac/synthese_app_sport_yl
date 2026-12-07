class Joueur {
  const Joueur({this.id, required this.nom, required this.equipe});

  final int? id;
  final String nom;
  final int equipe;

  Map<String, Object?> toMap() {
    return {'nom': nom, 'equipe': equipe};
  }

  static Joueur fromMap(Map<String, Object?> map) {
    return Joueur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      equipe: map['equipe'] as int,
    );
  }

  Joueur copyWith({int? id, String? nom, int? equipe}) {
    return Joueur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      equipe: equipe ?? this.equipe,
    );
  }
}
