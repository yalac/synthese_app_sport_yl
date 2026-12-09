Map<String, String> _sansAccent = <String, String>{
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'ô': 'o',
  'ö': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'œ': 'oe',
};

String normaliser(String texte) {
  final String propre = texte.toLowerCase().trim();
  final StringBuffer resultat = StringBuffer();

  for (final String caractere in propre.split('')) {
    resultat.write(_sansAccent[caractere] ?? caractere);
  }

  return resultat.toString();
}
