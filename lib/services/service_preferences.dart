abstract class ServicePreferences {
  Future<String?> lirePseudo();
  Future<void> ecrirePseudo(String pseudo);

  Future<String?> lireSport();
  Future<void> ecrireSport(String sport);

  Future<String?> lireTheme();
  Future<void> ecrireTheme(String theme);
}
