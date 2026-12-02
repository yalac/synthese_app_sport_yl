import 'package:material_ui/material_ui.dart';

void main() {
  runApp(MySportApp());
}

class MySportApp extends StatelessWidget {
  const MySportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(body: Center(child: Text("Mon application"))),
    );
  }
}
