import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class PageCreation extends StatefulWidget {
  const new({super.key});

  @override
  State<PageCreation> createState() => _PageCreationState();
}

class _PageCreationState extends State<PageCreation> {
  TextEditingController _nom1 = TextEditingController();
  TextEditingController _nom2 = TextEditingController();

  @override
  void dispose() {
    _nom1.dispose();
    _nom2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouveau match')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(children: []),
      ),
    );
  }
}
