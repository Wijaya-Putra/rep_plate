import 'dart:math';

import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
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
    final na = total.valueCount == 0 && total.naCount > 0;
    final value = na ? 'N/A' : formatAmount(total.sum.roundToDouble());
    return Column(children: [
      Semantics(
        container: true,
        label: '$label $value${goal == null ? ' g' : ' of $goal g'}',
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
      Text(goal == null ? '$label · g' : '$label · of $goal g', style: AppText.caption, textAlign: TextAlign.center),
      // Some entries have no value: the total leaves them out and says how many.
      if (!na && total.naCount > 0) Text('${total.naCount} N/A', style: AppText.caption),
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
