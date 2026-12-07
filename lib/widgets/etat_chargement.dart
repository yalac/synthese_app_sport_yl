import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';

class EtatChargement extends StatelessWidget {
  const EtatChargement({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
