import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'ui.dart';

class WeeklyReviewScreen extends StatefulWidget {
  const WeeklyReviewScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

typedef _Data = ({
  ReviewSettings settings,
  WeeklyReviewResult review,
  bool eatingWindowOn,
  TargetSuggestion? suggestion,
  String? warning,
  String prompt,
});

class _WeeklyReviewScreenState extends State<WeeklyReviewScreen> {
  late Future<_Data> _data = _load();

  // The backup retry runs here too, so its warning stays visible until the write works.
  // The prompt is made with the review, so Copy prompt copies the week on the screen.
  Future<_Data> _load() async {
    final review = await widget.app.weeklyReview.current();
    return (
      settings: await widget.app.weeklyReview.settings(),
      review: review,
      eatingWindowOn: (await widget.app.settings.read()).eatingWindowOn,
      suggestion: await widget.app.adaptiveTarget.suggestion(),
      warning: await widget.app.autoBackup.runIfDue(),
      prompt: await widget.app.coachPrompt.text(review),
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

  Future<void> _pickDay(String title, int current, ValueChanged<int> onPicked) async {
    final day = await pickOne<int>(context, title, [for (var i = 1; i <= 7; i++) (i, weekdayNames[i - 1])],
        selected: current);
    if (day != null) onPicked(day);
  }

  String _change(double? kg) {
    if (kg == null) return 'N/A';
    final text = kg.abs().toStringAsFixed(1);
    return '${text == '0.0' ? '' : kg > 0 ? '+' : '−'}$text kg';
  }

  String _count(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

  /// A group of the week: its big number, and the smaller numbers below it.
  Widget _group(String title, String value, [List<String> details = const []]) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppText.label),
          const SizedBox(height: 4),
          Text(value, style: AppText.stat.copyWith(fontSize: 30, height: 32 / 30)),
          for (final d in details) Padding(padding: const EdgeInsets.only(top: 2), child: Text(d, style: AppText.bodySmall)),
        ]),
      );

  /// Two cards in a row, as on the board; one below the other when the text has too little room.
  Widget _grid(List<Widget> cards) => LayoutBuilder(builder: (context, box) {
        const gap = 10.0;
        if ((box.maxWidth - gap) / 2 < MediaQuery.textScalerOf(context).scale(155)) {
          return Column(spacing: gap, children: cards);
        }
        return Column(spacing: gap, children: [
          for (var i = 0; i < cards.length; i += 2)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: gap, children: [
                Expanded(child: cards[i]),
                Expanded(child: cards[i + 1]),
              ]),
            ),
        ]);
      });

  List<Widget> _groups(WeeklyReviewResult r, {required bool eatingWindowOn}) {
    String kg(double? v) => v?.toStringAsFixed(1) ?? 'N/A';
    final skipped = [for (final (:slot, :days) in r.skipped) '${slot.name} × ${days.length}'].join(', ');
    final fast = r.averageFast;
    return [
      _grid([
        _group('Eating', r.avgKcal == null ? 'N/A' : '${thousands(r.avgKcal!)} kcal', [
          'avg per day${r.calorieTarget == null ? '' : ' · target ${thousands(r.calorieTarget!)}'}',
          'Average protein: ${r.avgProteinG == null ? 'N/A' : '${thousands(r.avgProteinG!)} g'}',
          'High-accuracy energy: ${r.highAccuracyShare == null ? 'N/A' : '${(r.highAccuracyShare! * 100).round()} %'}',
        ]),
        _group('Days on target', r.daysOnTarget == null || r.loggedDays == 0 ? 'N/A' : '${r.daysOnTarget} of ${r.loggedDays}'),
        _group('Training', _count(r.workouts, 'Workout'), [
          '${formatHms(r.trainingTime)} · ${_count(r.personalRecords, 'PR')}',
          'Volume: ${thousands(r.volumeKg)} kg',
        ]),
        _group('Weight', _change(r.trendChangeKg), [
          if (r.trendStartKg != null || r.trendEndKg != null) '${kg(r.trendStartKg)} → ${kg(r.trendEndKg)}',
        ]),
      ]),
      const SizedBox(height: 12),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
          const Text('Skipped and fasting', style: AppText.label),
          Text('Skipped: ${r.skippedCount}${skipped.isEmpty ? '' : ' · $skipped'}', style: AppText.body),
          if (eatingWindowOn)
            Text('Average fast: ${fast == null ? 'N/A' : '${fastingText(fast)} per day'}', style: AppText.body),
        ]),
      ),
    ];
  }

  Widget _setting(String label, String value, VoidCallback onTap) =>
      AppTile(title: label, trailing: Text(value, style: AppText.cardTitle), onTap: onTap);

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Weekly Review',
        footer: AppButton('Copy prompt', icon: LucideIcons.copy, onPressed: () async {
          // The week on the screen, also when a newer review came due meanwhile.
          final prompt = (await _data).prompt;
          await Clipboard.setData(ClipboardData(text: prompt));
          if (context.mounted) showToast(context, 'Prompt copied');
        }),
        body: FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (!snap.hasData) return const AppLoading();
            final (settings: s, review: r, :eatingWindowOn, :suggestion, :warning, :prompt) = snap.data!;
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text(dayRange(r.start, DateTime(r.start.year, r.start.month, r.start.day + 6)), style: AppText.label),
              const SizedBox(height: 12),
              ..._groups(r, eatingWindowOn: eatingWindowOn),
              if (warning != null) ...[
                const SizedBox(height: 12),
                AppCard(child: Text(warning, style: AppText.body.copyWith(color: AppColors.warningInk))),
              ],
              if (suggestion != null) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                    Text('Suggested Calorie Target: ${thousands(suggestion.kcal)} kcal', style: AppText.cardTitle),
                    Text('Estimated energy use: ${thousands(suggestion.energyUse)} kcal per day', style: AppText.bodySmall),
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
                    () => _pickDay('Review day', s.reviewDay, (d) => _save(s.copyWith(reviewDay: d)))),
                _setting('Review time', clockText(s.hour * 60 + s.minute), () async {
                  final t = await pickTime(context, DateTime(2000, 1, 1, s.hour, s.minute));
                  if (t != null) await _save(s.copyWith(hour: t.hour, minute: t.minute));
                }),
              ]),
            ]);
          },
        ),
      );
}
