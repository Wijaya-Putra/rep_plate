import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About')),
        body: ListView(padding: const EdgeInsets.all(16), children: const [
          Text('Rep & Plate'),
          SizedBox(height: 16),
          Text('Barcode data comes from Open Food Facts (openfoodfacts.org). '
              'It is available under the Open Database License (ODbL).'),
          SizedBox(height: 8),
          Text('Exercise data comes from free-exercise-db (Unlicense).'),
        ]),
      );
}
