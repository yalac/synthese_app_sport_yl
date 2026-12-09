String formaterDate(DateTime date) {
  final String jour = date.day.toString().padLeft(2, '0');
  final String mois = date.month.toString().padLeft(2, '0');
  return '$jour/$mois/${date.year}';
}

String formaterDuree(int secondes) {
  final int minutes = secondes ~/ 60;
  final int reste = secondes % 60;

  if (minutes == 0) {
    return '$reste s';
  }
  return '$minutes min $reste s';
}
