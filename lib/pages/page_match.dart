import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tp3_app_sport_yl/models/configuration_match.dart';

class PageMatch extends StatefulWidget {
  const PageMatch({super.key, required this.config});
  final ConfigurationMatch config;

  @override
  State<PageMatch> createState() => _PageMatchState();
}

class _PageMatchState extends State<PageMatch> {
  int _score1 = 0;
  int _score2 = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.config.sport.nom)),
      body: SizedBox(),
    );
  }
}
