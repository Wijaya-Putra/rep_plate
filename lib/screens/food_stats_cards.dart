import 'dart:math';

import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'ui.dart';

/// Food stats, day: eaten against the Calorie Target, and a ring for each macro.
class FoodDayCard extends StatelessWidget {
  const FoodDayCard({super.key, required this.totals, required this.targets});

  final Map<Nutrient, NutrientTotal> totals;
  final DailyTargets? targets;

  @override
  Widget build(BuildContext context) {
    final eaten = totals[Nutrient.energyKcal]!.sum;
    final target = targets?.kcal;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: 8, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Eaten', style: AppText.bodySmall),
            AppStat(formatAmount(eaten), unit: 'kcal', size: 34),
          ]),
          if (target != null)
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Calorie Target', style: AppText.bodySmall),
              Text('${formatAmount(target.toDouble())} kcal', style: AppText.cardTitle),
            ]),
        ]),
        if (target != null && target > 0)
          Padding(padding: const EdgeInsets.only(top: 12), child: AppProgressBar(eaten / target, height: 8)),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (label, n, goal, color) in [
            ('Protein', Nutrient.proteinG, targets?.proteinG, AppColors.primary),
            ('Carbs', Nutrient.carbohydrateG, targets?.carbsG, AppColors.sky),
            ('Fat', Nutrient.fatG, targets?.fatG, AppColors.warning),
          ])
            Expanded(child: _macro(label, totals[n]!, goal, color)),
        ]),
      ]),
    );
  }

  Widget _macro(String label, NutrientTotal total, int? goal, Color color) {
    final na = total.isNA;
    final value = na ? 'N/A' : formatAmount(total.sum.roundToDouble());
    return Column(children: [
      Semantics(
        container: true,
        label: '$label $value${goal == null ? ' g' : ' of ${thousands(goal)} g'}',
        excludeSemantics: true,
        child: SizedBox(
          width: 64,
          height: 64,
          child: CustomPaint(
            painter: _RingPainter(goal == null || goal <= 0 ? 0 : min(total.sum / goal, 1), color),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: AppText.stat.copyWith(fontSize: 18)))),
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(goal == null ? '$label · g' : '$label · of ${thousands(goal)} g', style: AppText.caption, textAlign: TextAlign.center),
      // Some entries have no value: the total leaves them out and says how many.
      if (total.leftOut > 0) Text('${total.leftOut} N/A', style: AppText.caption),
    ]);
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.fraction, this.color);

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = AppColors.page;
    canvas.drawArc(ring.deflate(6), 0, 2 * pi, false, paint);
    if (fraction <= 0) return;
    paint
      ..color = color
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(ring.deflate(6), -pi / 2, 2 * pi * fraction, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction || old.color != color;
}

/// Food stats, month: daily average, a bar for each week, and the days against the Calorie Target.
class FoodMonthCards extends StatelessWidget {
  const FoodMonthCards(this.month, {super.key, required this.today, required this.target, this.note});

  final FoodMonth month;
  final DateTime today;
  final int? target;

  /// Says how many entries the month leaves out.
  final Widget? note;

  static const _barArea = 110.0;

  @override
  Widget build(BuildContext context) {
    // The tallest bar stays below the top of the area, and the Calorie Target gives the bars their scale.
    final top = month.weeks.fold((target ?? 0).toDouble(), (m, w) => max(m, w.$2 ?? 0));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: 8, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Daily average', style: AppText.bodySmall),
              AppStat(formatAmount(month.dailyAverage ?? 0), unit: 'kcal', size: 34),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Days logged', style: AppText.bodySmall),
              Text('${month.daysLogged} of ${month.days}', style: AppText.cardTitle),
            ]),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (i, (from, kcal)) in month.weeks.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: _week(i, from, kcal, top)),
            ],
          ]),
          const SizedBox(height: 6),
          const Text('Average per day, by week', style: AppText.caption),
          ?note,
        ]),
      ),
      const SizedBox(height: 10),
      AppCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (label, days) in [
            ('Under target', month.underTarget),
            ('Over', month.over),
            ('Best streak', month.bestStreak),
          ])
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: AppText.caption),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AppStat(days == null ? '–' : '$days ${days == 1 ? 'day' : 'days'}', size: 24),
                ),
              ]),
            ),
        ]),
      ),
    ]);
  }

  Widget _week(int i, DateTime from, double? kcal, double top) {
    final next = i + 1 < month.weeks.length ? month.weeks[i + 1].$1 : DateTime(from.year, from.month + 1);
    final current = !today.isBefore(from) && today.isBefore(next);
    return Column(children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(kcal == null ? '' : formatAmount(kcal.roundToDouble()),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 4),
      SizedBox(
        height: _barArea,
        child: kcal == null || top <= 0
            ? null
            : Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 0.56,
                  child: Container(
                    height: kcal / top * _barArea * 0.9,
                    decoration: BoxDecoration(
                        color: current ? AppColors.primary : AppColors.primaryBarSoft,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                  ),
                ),
              ),
      ),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('Wk ${i + 1}',
            style: AppText.caption.copyWith(color: from.isAfter(today) ? AppColors.placeholder : AppColors.inkMuted)),
      ),
    ]);
  }
}

/// A bar for each day with a dashed line at [target]. Days with no value and days after [today] have no bar.
class StatsBars extends StatelessWidget {
  const StatsBars(this.days,
      {super.key, required this.today, required this.target, this.height = 100, this.targetAt = 0.86, this.isOver});

  final List<(DateTime, double)> days;
  final DateTime today;
  final int? target;
  final double height;

  /// The part of [height] under the dashed line, so a day over the target still fits.
  final double targetAt;

  /// The days with an amber bar.
  final bool Function(DateTime day)? isOver;

  @override
  Widget build(BuildContext context) {
    final maxValue = days.fold(0.0, (m, d) => max(m, d.$2));
    final target = this.target;
    final top = target == null ? (maxValue <= 0 ? 1.0 : maxValue) : max(maxValue, target / targetAt);
    final month = days.length > 7;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Stack(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, (d, value)) in days.indexed) ...[
            if (i > 0) SizedBox(width: month ? 1 : 4),
            Expanded(
              child: Column(children: [
                SizedBox(
                  height: height,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: d.isAfter(today) || value <= 0
                        ? null
                        : FractionallySizedBox(
                            widthFactor: days.length == 1 ? 0.09 : 0.6, // one bar is as wide as a bar of a week
                            child: Container(
                              height: value / top * height,
                              decoration: BoxDecoration(
                                  color: isOver?.call(d) ?? false
                                      ? AppColors.warning
                                      : d == today
                                          ? AppColors.primary
                                          : AppColors.primaryBarSoft,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 15,
                  child: OverflowBox(
                    maxWidth: 40,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        // A month has no room for every day: it labels one day in seven.
                        !month ? weekdayAbbrs[d.weekday - 1] : (i % 7 == 0 ? '${d.day}' : ''),
                        style: TextStyle(fontSize: 11, color: d.isAfter(today) ? AppColors.placeholder : AppColors.inkMuted),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ],
        ]),
        if (target != null)
          Positioned(left: 0, right: 0, top: height - target / top * height, child: const DashedLine()),
      ]),
    );
  }
}

/// Food stats: sugar for each day against the Sugar Target, with the average and the days over it.
class SugarCard extends StatelessWidget {
  const SugarCard(this.stats, {super.key, required this.today});

  final SugarStats stats;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final single = stats.days.length == 1;
    final overDays = stats.overDays;
    final over = overDays.length, incomplete = stats.daysIncomplete;
    final overText = single
        ? (over == 0 ? '' : 'Over the limit')
        : '$over ${over == 1 ? 'day' : 'days'} over the limit';
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: 8, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(single ? 'Sugar' : 'Sugar, daily average', style: AppText.bodySmall),
            AppStat(formatAmount(stats.average ?? 0), unit: 'g', size: 34),
          ]),
          if (overText.isNotEmpty)
            Text(overText,
                style: AppText.bodySmall
                    .copyWith(fontWeight: FontWeight.w600, color: over == 0 ? null : AppColors.warningDeep)),
        ]),
        StatsBars(
          [for (final (d, s) in stats.days) (d, s?.grams ?? 0)],
          today: today,
          target: stats.limit,
          height: 80,
          targetAt: 0.57,
          isOver: overDays.contains,
        ),
        const SizedBox(height: 6),
        Text('Dashed line: Sugar Target (${stats.limit} g). Amber bars are over it.', style: AppText.caption),
        if (incomplete > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
                single ? 'Sugar incomplete.' : 'Sugar incomplete on $incomplete ${incomplete == 1 ? 'day' : 'days'}.',
                style: AppText.caption),
          ),
      ]),
    );
  }
}
