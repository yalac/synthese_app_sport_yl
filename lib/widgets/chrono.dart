import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:synthese_app_sport_yl/utils/format.dart';

class Chrono extends StatefulWidget {
  const Chrono({super.key, required this.debut});

  final DateTime debut;

  @override
  State<Chrono> createState() => _ChronoState();
}

class _ChronoState extends State<Chrono> {
  Timer? _minuterie;

  @override
  void initState() {
    super.initState();
    _minuterie = Timer.periodic(Duration(seconds: 1), (_) {
      if (!mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _minuterie?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int secondes = DateTime.now().difference(widget.debut).inSeconds;

    return Text(formaterDuree(secondes));
  }
}
