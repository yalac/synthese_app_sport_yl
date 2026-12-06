abstract class ServicePreferences {
  Future<String?> lirePseudo();
  Future<void> ecrirePseudo(String pseudo);

  Future<String?> lirSport();
  Future<void> ecrireSport(String sport);
}
