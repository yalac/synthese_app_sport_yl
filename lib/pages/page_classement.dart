import 'package:material_ui/material_ui.dart';

class PageClassement extends StatefulWidget {
  const PageClassement({super.key});

  @override
  State<PageClassement> createState() => _PageClassementState();
}

class _PageClassementState extends State<PageClassement> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Classement')),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(children: []),
      ),
    );
  }
}
