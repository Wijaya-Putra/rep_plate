import 'package:material_ui/material_ui.dart';

/// Placeholder pages for the Profile 2x2 grid. Ticket #62 replaces each one.
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: Text('Coming soon')),
      );
}

class StatisticsPage extends _Placeholder {
  const StatisticsPage({super.key}) : super('Statistics');
}

class ExercisesShortcutPage extends _Placeholder {
  const ExercisesShortcutPage({super.key}) : super('Exercises');
}

class MeasuresPage extends _Placeholder {
  const MeasuresPage({super.key}) : super('Measures');
}

class CalendarPage extends _Placeholder {
  const CalendarPage({super.key}) : super('Calendar');
}
