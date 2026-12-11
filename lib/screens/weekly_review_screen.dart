import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import '../format.dart';

class WeeklyReviewScreen extends StatefulWidget {
  const WeeklyReviewScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends State<WeeklyReviewScreen> {
  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // The backup retry runs here too, so its warning stays visible until the write works.
  Future<(ReviewSettings, WeeklyReviewResult, TargetSuggestion?, String?)> _load() async => (
        await widget.app.weeklyReview.settings(),
        await widget.app.weeklyReview.current(),
        await widget.app.adaptiveTarget.suggestion(),
        await widget.app.autoBackup.runIfDue(),
      );

  Future<void> _answer(Future<void> Function() action) async {
    await action();
    setState(() {});
  }

  Future<void> _save(ReviewSettings s) async {
    await widget.app.weeklyReview.saveSettings(s);
    setState(() {});
  }

  String _kg(double? v) => v == null ? 'N/A' : '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} kg';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Weekly Review')),
        body: FutureBuilder(
          future: _load(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final (s, r, suggestion, warning) = snap.data!;
            final kcal = r.avgKcal == null ? 'N/A' : '${r.avgKcal!.round()} kcal';
            final target = r.calorieTarget == null ? '' : ' of ${r.calorieTarget} kcal target';
            final protein = r.avgProteinG == null ? 'N/A' : '${r.avgProteinG!.round()} g';
            final high = r.highAccuracyShare == null ? 'N/A' : '${(r.highAccuracyShare! * 100).round()} %';
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('Week of ${isoDate(r.start)}',
                  style: Theme.of(context).textTheme.titleMedium),
              ListTile(title: const Text('Workouts'), trailing: Text('${r.workouts}')),
              ListTile(title: const Text('Volume'), trailing: Text('${r.volumeKg.round()} kg')),
              ListTile(title: const Text('Average daily energy'), subtitle: Text('$kcal$target'), trailing: null),
              ListTile(title: const Text('Average protein'), trailing: Text(protein)),
              ListTile(title: const Text('Weight trend change'), trailing: Text(_kg(r.trendChangeKg))),
              ListTile(title: const Text('Energy from High-accuracy entries'), trailing: Text(high)),
              if (warning != null) ListTile(leading: const Icon(Icons.warning), title: Text(warning)),
              if (suggestion != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Suggested Calorie Target: ${suggestion.kcal} kcal',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('Estimated energy use: ${suggestion.energyUse.round()} kcal per day'),
                      Row(children: [
                        FilledButton(
                            onPressed: () => _answer(widget.app.adaptiveTarget.confirm), child: const Text('Confirm')),
                        const SizedBox(width: 8),
                        OutlinedButton(
                            onPressed: () => _answer(widget.app.adaptiveTarget.reject), child: const Text('Reject')),
                      ]),
                    ]),
                  ),
                ),
              const Divider(),
              OutlinedButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: await widget.app.coachPrompt.text()));
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copied')));
                },
                child: const Text('Copy prompt for AI coach'),
              ),
              const Divider(),
              DropdownButtonFormField<int>(
                initialValue: s.weekStartDay,
                decoration: const InputDecoration(labelText: 'Week starts on'),
                items: [for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text(_days[i - 1]))],
                onChanged: (d) => _save(s.copyWith(weekStartDay: d)),
              ),
              DropdownButtonFormField<int>(
                initialValue: s.reviewDay,
                decoration: const InputDecoration(labelText: 'Review day'),
                items: [for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text(_days[i - 1]))],
                onChanged: (d) => _save(s.copyWith(reviewDay: d)),
              ),
              ListTile(
                title: const Text('Review time'),
                trailing: Text(TimeOfDay(hour: s.hour, minute: s.minute).format(context)),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: s.hour, minute: s.minute));
                  if (t != null) {
                    await _save(s.copyWith(hour: t.hour, minute: t.minute));
                  }
                },
              ),
            ]);
          },
        ),
      );
}
