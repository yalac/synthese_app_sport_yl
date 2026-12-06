import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:tp3_app_sport_yl/models/sport.dart';
import 'package:tp3_app_sport_yl/providers/preferences_provider.dart';

class PageParametres extends StatefulWidget {
  const PageParametres({super.key});

  @override
  State<PageParametres> createState() => _PageParametresState();
}

class _PageParametresState extends State<PageParametres> {
  final TextEditingController _pseudo = TextEditingController();
  String _sport = Sport.badminton.id;

  @override
  void initState() {
    super.initState();
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    _pseudo.text = prefs.pseudo;
    _sport = prefs.sport;
  }

  @override
  void dispose() {
    _pseudo.dispose();
    super.dispose();
  }

  @override
  Future<void> _enregistrer() async {
    final PreferencesProvider prefs = context.read<PreferencesProvider>();
    await prefs.setPseudo(_pseudo.text.trim());
    await prefs.setSport(_sport);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Préférence enregistrées')));
  }

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
