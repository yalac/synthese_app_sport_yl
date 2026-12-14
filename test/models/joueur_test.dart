import 'package:flutter_test/flutter_test.dart';
import 'package:synthese_app_sport_yl/models/joueur.dart';

void main() {
  group('Joueur', () {
    test('toMap ecrit le nom de l\'equipe', () {
      Joueur joueur = Joueur(nom: 'Yanis', equipe: 1);
      expect(joueur.toMap(), <String, Object?>{'nom': 'Yanis', 'equipe': 1});
    });

    test('fromMap relit un joueur complet', () {
      Joueur joueur = Joueur.fromMap(<String, Object?>{
        'id': 3,
        'nom': 'Lina',
        'equipe': 2,
      });
      expect(joueur.id, 3);
      expect(joueur.nom, 'Lina');
      expect(joueur.equipe, 2);
    });

    test('fromMap accepte un id absent', () {
      Joueur joueur = Joueur.fromMap(<String, Object?>{
        'nom': 'Sam',
        'equipe': 1,
      });
      expect(joueur.id, isNull);
    });

    test('copyWith garde les champ non fournis', () {
      Joueur joueur = Joueur(id: 5, nom: 'Yanis', equipe: 1);
      Joueur copie = joueur.copyWith(nom: 'Yanis2');
      expect(copie.id, 5);
      expect(copie.nom, 'Yanis2');
      expect(copie.equipe, 1);

      Joueur repli = joueur.copyWith();
      expect(repli.id, 5);
      expect(repli.nom, 'Yanis');
      expect(repli.equipe, 1);
    });
  });
}
