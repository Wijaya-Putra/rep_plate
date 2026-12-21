import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'format_home.dart';
import 'ui.dart';

class WeeklyReviewScreen extends StatefulWidget {
  const WeeklyReviewScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends State<WeeklyReviewScreen> {
  late Future<(ReviewSettings, WeeklyReviewResult, TargetSuggestion?, String?, String)> _data = _load();

  // The backup retry runs here too, so its warning stays visible until the write works.
  // The prompt is made with the review, so Copy prompt copies the week on the screen.
  Future<(ReviewSettings, WeeklyReviewResult, TargetSuggestion?, String?, String)> _load() async {
    final review = await widget.app.weeklyReview.current();
    return (
      await widget.app.weeklyReview.settings(),
      review,
      await widget.app.adaptiveTarget.suggestion(),
      await widget.app.autoBackup.runIfDue(),
      await widget.app.coachPrompt.text(review),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    await action();
    if (mounted) {
      setState(() {
        _data = _load();
      });
    }
  }

  Future<void> _save(ReviewSettings s) => _run(() => widget.app.weeklyReview.saveSettings(s));

  Future<void> _pickDay(String title, ValueChanged<int> onPicked) async {
    final day = await pickOne<int>(context, title, [for (var i = 1; i <= 7; i++) (i, weekdayNames[i - 1])]);
    if (day != null) onPicked(day);
  }

  String _kg(double? v) => v == null ? 'N/A' : '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} kg';

  Widget _value(String label, String value) => AppTile(title: label, trailing: Text(value, style: AppText.cardTitle));

  Widget _setting(String label, String value, VoidCallback onTap) =>
      AppTile(title: label, trailing: Text(value, style: AppText.cardTitle), onTap: onTap);

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Weekly Review',
        footer: AppButton('Copy prompt', icon: LucideIcons.copy, onPressed: () async {
          // The week on the screen, also when a newer review came due meanwhile.
          final (_, _, _, _, prompt) = await _data;
          await Clipboard.setData(ClipboardData(text: prompt));
          if (context.mounted) showToast(context, 'Prompt copied');
        }),
        body: FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (!snap.hasData) return const AppLoading();
            final (s, r, suggestion, warning, prompt) = snap.data!;
            final kcal = r.avgKcal == null ? 'N/A' : '${r.avgKcal!.round()} kcal';
            final target = r.calorieTarget == null ? '' : ' of ${r.calorieTarget} kcal target';
            final protein = r.avgProteinG == null ? 'N/A' : '${r.avgProteinG!.round()} g';
            final high = r.highAccuracyShare == null ? 'N/A' : '${(r.highAccuracyShare! * 100).round()} %';
            final time = '${s.hour.toString().padLeft(2, '0')}:${s.minute.toString().padLeft(2, '0')}';
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('Week of ${isoDate(r.start)}', style: AppText.sectionTitle),
              const SizedBox(height: 8),
              AppGroup(children: [
                _value('Workouts', '${r.workouts}'),
                _value('Volume', '${r.volumeKg.round()} kg'),
                AppTile(title: 'Average daily energy', subtitle: '$kcal$target'),
                _value('Average protein', protein),
                AppTile(
                    title: 'Skipped Meal Slots',
                    subtitle: r.skipped.isEmpty ? null : [for (final (:slot, :days) in r.skipped) '${slot.name} × ${days.length}'].join(', '),
                    trailing: Text('${r.skippedCount}', style: AppText.cardTitle)),
                _value('Weight trend change', _kg(r.trendChangeKg)),
                _value('Energy from High-accuracy entries', high),
              ]),
              if (warning != null) ...[
                const SizedBox(height: 12),
                AppCard(child: Text(warning, style: AppText.body.copyWith(color: AppColors.warningInk))),
              ],
              if (suggestion != null) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                    Text('Suggested Calorie Target: ${suggestion.kcal} kcal', style: AppText.cardTitle),
                    Text('Estimated energy use: ${suggestion.energyUse.round()} kcal per day', style: AppText.bodySmall),
                    AppButton('Confirm', onPressed: () => _run(widget.app.adaptiveTarget.confirm)),
                    AppButton('Reject',
                        kind: AppButtonKind.outline, onPressed: () => _run(widget.app.adaptiveTarget.reject)),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 4, children: [
                  const Text('Next steps from an AI', style: AppText.cardTitle),
                  const Text(
                      'Copy the prompt, paste it into your AI chat, and it suggests next steps for your week. '
                      'Nothing leaves your phone until you paste it.',
                      style: AppText.bodySmall),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: AppColors.divider, borderRadius: BorderRadius.circular(AppRadius.input)),
                    child: Text(prompt, maxLines: 4, overflow: TextOverflow.ellipsis, style: AppText.caption),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              AppGroup(children: [
                _setting('Review day', weekdayNames[s.reviewDay - 1],
                    () => _pickDay('Review day', (d) => _save(s.copyWith(reviewDay: d)))),
                _setting('Review time', time, () async {
                  final t = await pickTime(context, DateTime(2000, 1, 1, s.hour, s.minute));
                  if (t != null) await _save(s.copyWith(hour: t.hour, minute: t.minute));
                }),
              ]),
            ]);
          },
        ),
      );
}
