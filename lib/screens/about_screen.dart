import 'package:flutter/widgets.dart';

import '../design.dart';
import 'ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'About',
        body: ListView(padding: const EdgeInsets.all(16), children: const [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
              Text('Rep & Plate', style: AppText.sectionTitle),
              Text('Barcode data comes from Open Food Facts (openfoodfacts.org). '
                  'It is available under the Open Database License (ODbL).', style: AppText.body),
              Text('Exercise data comes from free-exercise-db (Unlicense).', style: AppText.body),
            ]),
          ),
        ]),
      );
}
