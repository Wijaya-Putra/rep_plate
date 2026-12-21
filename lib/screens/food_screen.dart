import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../dates.dart';
import '../design.dart';
import 'day_picker_sheet.dart';
import '../eating_window/eating_window.dart';
import '../eating_window/fasting.dart';
import 'eating_window_screen.dart';
import 'food_form_screen.dart';
import 'food_log_screen.dart';
import 'food_stats_cards.dart';
import 'format_home.dart';
import 'scan_label_screen.dart';
import 'meal_slot_options_sheet.dart';
import 'meal_slots_screen.dart';
import 'quick_add_screen.dart';
import 'foods_screen.dart';
import 'sugar_incomplete_sheet.dart';
import 'ui.dart';

/// Food tab: white header with Saved Meals and Meal Slots, a Diary / Stats toggle, then the view.
/// Add a view by adding an entry to [_views].
class FoodTab extends StatefulWidget {
  const FoodTab({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for "today".
  final DateTime? now;

  @override
  State<FoodTab> createState() => _FoodTabState();
}

class _FoodTabState extends State<FoodTab> {
  String _view = 'diary';
  final _diary = GlobalKey<FoodDailyState>();

  late final _views = <String, (String, Widget Function())>{
    'diary': ('Diary', () => FoodDaily(key: _diary, app: widget.app, now: widget.now)),
    'stats': ('Stats', () => FoodStats(app: widget.app, now: widget.now)),
  };

  void _push(Widget screen) => pushScreen<void>(context, screen);

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.page,
        child: Column(children: [
          ColoredBox(
            color: AppColors.card,
            child: SafeArea(
              bottom: false,
              child: Column(children: [
                Container(
                  height: 56,
                  padding: const EdgeInsets.only(left: 16, right: 6),
                  child: Row(children: [
                    const Expanded(child: Text('Food', style: AppText.pageTitle)),
                    if (_view == 'diary')
                      AppIconButton(
                          icon: LucideIcons.calendar,
                          tooltip: 'Pick a day',
                          onPressed: () => _diary.currentState?.pickDay()),
                    AppIconButton(
                        icon: LucideIcons.apple,
                        tooltip: 'Foods',
                        onPressed: () => _push(FoodsScreen(app: widget.app))),
                    AppIconButton(
                        icon: LucideIcons.slidersVertical,
                        tooltip: 'Meal Slots settings',
                        onPressed: () => _push(MealSlotsScreen(app: widget.app))),
                  ]),
                ),
                AppUnderlineTabs<String>(
                  value: _view,
                  options: [for (final e in _views.entries) (e.key, e.value.$1)],
                  onChanged: (v) => setState(() => _view = v),
                ),
              ]),
            ),
          ),
          Expanded(child: _views[_view]!.$2()),
        ]),
      );
}

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// One day of food: week strip, kcal left, and a card for each Meal Slot.
class FoodDaily extends StatefulWidget {
  const FoodDaily({super.key, required this.app, this.now, this.day});

  final AppLayer app;
  final DateTime? now;

  /// The day to show first (default today).
  final DateTime? day;

  @override
  State<FoodDaily> createState() => FoodDailyState();
}

class FoodDailyState extends State<FoodDaily> {
  late final DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late DateTime _day = widget.day == null ? _today : dateOnly(widget.day!);
  late Future<List<Object?>> _data = _load();

  AppLayer get app => widget.app;

  /// The Eating Window when on; entries outside it get a soft marker.
  EatingWindow? _window;

  /// Ids of the Meal Slots skipped on [_day].
  Set<int> _skipped = const {};

  @override
  void initState() {
    super.initState();
    app.addListener(_reload);
  }

  @override
  void dispose() {
    app.removeListener(_reload);
    super.dispose();
  }

  Future<List<Object?>> _load() => Future.wait([
        app.foodLog.entries(_day),
        app.foodLog.mealSlots(),
        app.targets.today(),
        app.trainingStats.caloriesBurntOn(_day),
        app.foodLog.recentDays(_day),
        app.settings.read(),
        app.foodLog.lastEatenBefore(widget.now ?? DateTime.now()),
        app.foodLog.skippedOn(_day),
      ]);

  void _reload() => setState(() {
        _data = _load();
      });

  void _select(DateTime d) => setState(() {
        _day = d;
        _data = _load();
      });

  /// The calendar popup: any day up to today.
  Future<void> pickDay() async {
    final d = await showDayPicker(context, app, selected: _day, today: _today);
    if (d != null && mounted) _select(d);
  }

  /// A swipe on the strip moves a week; the day stays the same weekday, never after today.
  void _shiftWeek(int by) {
    final d = _addDays(_day, 7 * by);
    _select(d.isAfter(_today) ? _today : d);
  }

  Widget _strip() {
    final first = startOfWeek(_day, weekStartDay(context));
    return GestureDetector(
      onHorizontalDragEnd: (e) {
        final v = e.primaryVelocity ?? 0;
        if (v > 200) _shiftWeek(-1);
        if (v < -200) _shiftWeek(1);
      },
      child: Container(
        color: AppColors.card,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(children: [
          for (var i = 0; i < 7; i++) _dayCell(_addDays(first, i)),
        ]),
      ),
    );
  }

  Widget _dayCell(DateTime d) {
    final selected = d == _day;
    final future = d.isAfter(_today);
    final color = selected ? AppColors.white : (future ? AppColors.placeholder : AppColors.inkMuted);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: !future,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: future ? null : () => _select(d),
          child: Container(
            height: 52,
            decoration: selected
                ? BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.input))
                : null,
            child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(weekdayAbbrs[d.weekday - 1], style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
              const SizedBox(height: 2),
              Text('${d.day}',
                  style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: color)),
            ])),
          ),
        ),
      ),
    );
  }

  Widget _summary(List<FoodLogEntry> entries, double eaten, double burnt, int? target, AppSettings settings, DateTime? lastEaten) {
    final sugar = sugarOf(entries);
    final available = target == null ? null : target + burnt;
    final left = available == null ? null : available - eaten;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border.symmetric(horizontal: BorderSide(color: AppColors.border))),
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: 8, children: [
            left == null
                ? AppStat(formatAmount(eaten), unit: 'kcal eaten')
                : AppStat(formatAmount(left.abs()), unit: left < 0 ? 'kcal over' : 'kcal left'),
            Text(left == null ? '${formatAmount(burnt)} burnt' : '${formatAmount(eaten)} eaten · ${formatAmount(burnt)} burnt',
                style: AppText.bodySmall),
          ]),
        ),
        if (available != null && available > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppProgressBar(eaten / available, track: AppColors.border),
          ),
        if (settings.eatingWindowOn) _windowLine(settings.eatingWindow, lastEaten),
        _numberRow(totalsOf(entries.map((e) => e.amounts)), sugar, settings.sugarTargetG),
        if (sugar.incomplete)
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showSugarIncomplete(context, app, _day, now: widget.now),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 6),
                child: Text(_incompleteText(sugar), style: AppText.caption),
              ),
            ),
          ),
      ]),
    );
  }

  /// Carbs, Sugar, Protein and Fat of the day. Sugar is amber over the Sugar Target.
  Widget _numberRow(Map<Nutrient, NutrientTotal> totals, SugarTotal sugar, int limit) {
    String text(Nutrient n) =>
        totals[n]!.valueCount == 0 && totals[n]!.naCount > 0 ? 'N/A' : '${formatAmount(totals[n]!.sum)} g';
    Widget cell(String label, String value, {bool over = false, int flex = 4}) => Expanded(
          flex: flex,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: AppText.caption.copyWith(
                    fontSize: 11,
                    color: over ? AppColors.warningDeep : null,
                    fontWeight: over ? FontWeight.w600 : null)),
            Text(value,
                style: AppText.cardTitle.copyWith(
                    fontWeight: FontWeight.w700, color: over ? AppColors.warningDeep : AppColors.ink)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 8, children: [
        cell('Carbs', text(Nutrient.carbohydrateG)),
        // Wider, so that its label stays on one line.
        cell('Sugar · limit $limit', '${formatAmount(sugar.grams)} g', over: sugar.isOver(limit), flex: 5),
        cell('Protein', text(Nutrient.proteinG)),
        cell('Fat', text(Nutrient.fatG)),
      ]),
    );
  }

  /// "Sugar incomplete · 2 Foods and 1 Quick Add have no sugar value".
  String _incompleteText(SugarTotal sugar) {
    final foods = sugar.foods.length, quick = sugar.quickAdds;
    final what = [
      if (foods > 0) '$foods ${foods == 1 ? 'Food' : 'Foods'}',
      if (quick > 0) '$quick ${quick == 1 ? 'Quick Add' : 'Quick Adds'}',
    ].join(' and ');
    return 'Sugar incomplete · $what ${foods + quick == 1 ? 'has' : 'have'} no sugar value';
  }

  /// "Eating Window 12:00 - 20:00 - fasting 14:20"; the fast only shows for today.
  Widget _windowLine(EatingWindow w, DateTime? lastEaten) {
    final now = widget.now ?? DateTime.now();
    final fast = _day == _today && lastEaten != null ? ' · fasting ${fastingText(now.difference(lastEaten))}' : '';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _push(EatingWindowScreen(app: app, now: widget.now)),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          const Icon(LucideIcons.clock, size: 15, color: AppColors.primaryDark),
          const SizedBox(width: 8),
          Expanded(child: Text('Eating Window ${clockText(w.start)} – ${clockText(w.end)}$fast', style: AppText.bodySmall)),
        ]),
      ),
    );
  }

  void _push(Widget screen) => pushScreen<void>(context, screen);

  void _add(int? slot) =>
      pushScreen<void>(context, FoodPickerScreen(app: app, day: _day, slot: slot, now: widget.now));

  Future<void> _scan() async {
    final food = await pushScreen<Food>(context, ScanLabelScreen(app: app));
    if (food != null && mounted) {
      await pushScreen<void>(context, EntryScreen(app: app, foodName: food.name, food: food, day: _day, now: widget.now));
    }
  }

  Widget _addButton(String name) => Semantics(
        button: true,
        label: 'Add food to $name',
        child: const SizedBox(
            width: 44, height: 44, child: Icon(LucideIcons.plus, size: 22, color: AppColors.primary)),
      );

  Widget _optionsButton(MealSlot slot, bool canCopy) => Semantics(
        button: true,
        label: '${slot.name} options',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showMealSlotOptions(context, app, day: _day, slot: slot, today: _today, canCopy: canCopy),
          child: const SizedBox(width: 44, height: 44, child: Icon(LucideIcons.ellipsis, size: 20, color: AppColors.inkMuted)),
        ),
      );

  Widget _slotHeader(MealSlot slot, String? detail, {required double height, required bool canCopy}) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _add(slot.id),
        child: Container(
          height: height,
          padding: EdgeInsets.only(left: 16, right: 2),
          child: Row(children: [
            Expanded(
              child: Text.rich(TextSpan(style: AppText.cardTitle, children: [
                TextSpan(text: slot.name),
                if (_skipped.contains(slot.id))
                  const WidgetSpan(alignment: PlaceholderAlignment.middle, child: _SkippedChip())
                else if (detail != null) TextSpan(text: ' · $detail', style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w500)),
              ])),
            ),
            _optionsButton(slot, canCopy),
            _addButton(slot.name),
          ]),
        ),
      );

  Widget _entryRow(FoodLogEntry e) {
    final kcal = e.amount(Nutrient.energyKcal);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pushScreen<void>(
          context,
          e.isQuickAdd
              ? QuickAddScreen(app: app, entry: e, now: widget.now)
              : EntryScreen(app: app, foodName: e.foodName, entry: e, now: widget.now)),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
        child: Row(children: [
          Expanded(
            child: Text.rich(
              TextSpan(style: const TextStyle(fontSize: 15, color: AppColors.ink), children: [
                TextSpan(text: e.foodName),
                if (!e.isQuickAdd) TextSpan(text: ' · ${e.amountText}', style: AppText.bodySmall),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_window != null && !_window!.contains(e.at))
            Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Semantics(
                    label: 'Outside Eating Window',
                    child: const Icon(LucideIcons.clock, size: 14, color: AppColors.placeholder))),
          const SizedBox(width: 8),
          Text(kcal == null ? 'N/A' : formatAmount(kcal), style: AppText.bodySmall.copyWith(fontSize: 14)),
        ]),
      ),
    );
  }

  Widget _emptyCard() {
    final title = switch (_today.difference(_day).inDays) {
      0 => 'Nothing logged today',
      1 => 'Nothing logged yesterday',
      _ => 'Nothing logged this day',
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(children: [
        Container(
          width: 56,
          height: 56,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(16)),
          child: const Icon(LucideIcons.utensils, size: 28, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text(
          'Add what you eat to each Meal Slot. Scanning a label is the fastest way to add a new food.',
          style: TextStyle(fontSize: 14, height: 20 / 14, color: AppColors.inkMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        AppButton('Log food', icon: LucideIcons.plus, onPressed: () => _add(null)),
        const SizedBox(height: 8),
        AppButton('Scan a label', kind: AppButtonKind.tint, icon: LucideIcons.scanText, onPressed: _scan),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Object?>>(
        future: _data,
        builder: (context, snapshot) {
          final d = snapshot.data;
          final entries = d == null ? <FoodLogEntry>[] : d[0] as List<FoodLogEntry>;
          final slots = d == null ? <MealSlot>[] : d[1] as List<MealSlot>;
          final target = d == null ? null : (d[2] as DailyTargets?)?.kcal;
          final burnt = d == null ? 0.0 : d[3] as double;
          final settings = d == null ? null : d[5] as AppSettings;
          final lastEaten = d == null ? null : d[6] as DateTime?;
          _skipped = d == null ? const {} : d[7] as Set<int>;
          _window = settings != null && settings.eatingWindowOn ? settings.eatingWindow : null;
          double kcalOf(Iterable<FoodLogEntry> es) => es.fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0));
          final empty = entries.isEmpty;
          final canCopy = d != null && (d[4] as List<FoodDay>).isNotEmpty;
          final summary = d != null ? _summary(entries, kcalOf(entries), burnt, target, settings!, lastEaten) : const SizedBox(height: 70);
          // With very large text the pinned summary leaves no room for the list, so it scrolls with it.
          final scrollSummary = MediaQuery.textScalerOf(context).scale(1) > 1.5;
          return Column(children: [
            _strip(),
            if (!scrollSummary) summary,
            Expanded(
              child: d == null
                  ? const SizedBox.shrink()
                  : ListView(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), children: [
                      if (scrollSummary) ...[summary, const SizedBox(height: 8)],
                      if (empty) ...[_emptyCard(), const SizedBox(height: 8)],
                      for (final s in slots) ...[
                        _slotCard(s, entries.where((e) => e.slotId == s.id).toList(), dayEmpty: empty, canCopy: canCopy),
                        SizedBox(height: empty ? 8 : 10),
                      ],
                    ]),
            ),
          ]);
        },
      );

  Widget _slotCard(MealSlot slot, List<FoodLogEntry> es, {required bool dayEmpty, required bool canCopy}) {
    if (dayEmpty) {
      return Container(
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.card)),
        child: _slotHeader(slot, null, height: 52, canCopy: canCopy),
      );
    }
    if (es.isEmpty) {
      return CustomPaint(
        foregroundPainter: const _DashedBorder(),
        child: Container(
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14)),
          child: _slotHeader(slot, 'nothing logged', height: 48, canCopy: canCopy),
        ),
      );
    }
    final kcal = es.fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0));
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(children: [
        _slotHeader(slot, '${formatAmount(kcal)} kcal · ${formatAmount(sugarOf(es).grams)} g sugar', height: 48, canCopy: canCopy),
        for (final e in es) _entryRow(e),
      ]),
    );
  }
}

/// The grey "Skipped" label after the name of a Skipped Meal Slot.
class _SkippedChip extends StatelessWidget {
  const _SkippedChip();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(11)),
        child: Text('Skipped', style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.inkMuted)),
      );
}

/// 1 px dashed outline of a 14 px rounded box.
class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.handle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(const Offset(0.5, 0.5) & Size(size.width - 1, size.height - 1), const Radius.circular(14)));
    for (final m in path.computeMetrics()) {
      for (var at = 0.0; at < m.length; at += 7) {
        canvas.drawPath(m.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => false;
}

const _slotColors = [AppColors.primary, AppColors.sky, AppColors.warning, AppColors.placeholder];

/// Food stats. Day: eaten and macros. Week: bars per day against the Calorie Target. Month: weekly averages.
/// Day and week also show kcal per Meal Slot.
class FoodStats extends StatefulWidget {
  const FoodStats({super.key, required this.app, this.now});

  final AppLayer app;
  final DateTime? now;

  @override
  State<FoodStats> createState() => _FoodStatsState();
}

class _FoodStatsState extends State<FoodStats> {
  FoodPeriod _period = FoodPeriod.week;
  late final DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late DateTime _anchor = _today;
  late Future<List<Object?>> _data = _load();

  AppLayer get app => widget.app;

  @override
  void initState() {
    super.initState();
    app.addListener(_reload);
  }

  @override
  void dispose() {
    app.removeListener(_reload);
    super.dispose();
  }

  Future<List<Object?>> _load() => Future.wait([
        app.foodLog.kcalBySlot(_period, _anchor),
        app.foodLog.naEnergyCount(_period, _anchor),
        app.foodLog.kcalByDay(_period, _anchor),
        app.targets.today(),
        app.foodLog.dayTotals(_anchor),
        app.foodMonth(_anchor, today: _today),
      ]);

  void _reload() => setState(() {
        _data = _load();
      });

  void _set(FoodPeriod p, DateTime a) => setState(() {
        _period = p;
        _anchor = a;
        _data = _load();
      });

  void _move(int by) {
    final to = switch (_period) {
      FoodPeriod.day => _addDays(_anchor, by),
      FoodPeriod.week => _addDays(_anchor, 7 * by),
      FoodPeriod.month => DateTime(_anchor.year, _anchor.month + by, 1),
    };
    _set(_period, to.isAfter(_today) ? _today : to);
  }

  /// True when the period on screen holds today: there is nothing later to show.
  bool get _current => switch (_period) {
        FoodPeriod.day => !_anchor.isBefore(_today),
        FoodPeriod.week => !startOfWeek(_anchor, weekStartDay(context)).isBefore(startOfWeek(_today, weekStartDay(context))),
        FoodPeriod.month => !DateTime(_anchor.year, _anchor.month).isBefore(DateTime(_today.year, _today.month)),
      };

  String get _label {
    final d = _anchor;
    return switch (_period) {
      FoodPeriod.day => '${d == _today ? 'Today, ' : ''}${weekdayAbbrs[d.weekday - 1]} ${d.day} ${monthAbbr(d)}',
      FoodPeriod.week => () {
          final first = startOfWeek(d, weekStartDay(context));
          final last = _addDays(first, 6);
          return first.month == last.month
              ? '${first.day} – ${last.day} ${monthAbbr(last)}'
              : '${first.day} ${monthAbbr(first)} – ${last.day} ${monthAbbr(last)}';
        }(),
      FoodPeriod.month => '${monthNames[d.month - 1]} ${d.year}',
    };
  }

  String get _name => _period.name; // day, week, month

  Widget _navButton(IconData icon, String label, VoidCallback? onTap) => AppIconButton(
      icon: icon, tooltip: label, color: onTap == null ? AppColors.placeholder : null, onPressed: onTap);

  Widget _chart(List<(DateTime, double)> days, int? target) {
    const barArea = 100.0;
    final maxK = days.fold(0.0, (m, d) => d.$2 > m ? d.$2 : m);
    // The Calorie Target sits at 86 % of the bar area, so a day over target still fits.
    final scaleMax = target == null ? (maxK <= 0 ? 1.0 : maxK) : (maxK > target / 0.86 ? maxK : target / 0.86);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Stack(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, (d, k)) in days.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Column(children: [
                SizedBox(
                  height: barArea,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: d.isAfter(_today) || k <= 0
                        ? null
                        : FractionallySizedBox(
                            widthFactor: 0.6,
                            child: Container(
                              height: k / scaleMax * barArea,
                              decoration: BoxDecoration(
                                  color: d == _today ? AppColors.primary : AppColors.primaryBarSoft,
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
                    child: Text(
                      weekdayAbbrs[d.weekday - 1],
                      style: TextStyle(fontSize: 11, color: d.isAfter(_today) ? AppColors.placeholder : AppColors.inkMuted),
                    ),
                  ),
                ),
              ]),
            ),
          ],
        ]),
        if (target != null)
          Positioned(
            left: 0,
            right: 0,
            top: barArea - target / scaleMax * barArea,
            child: const DashedLine(),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        AppSegmented<FoodPeriod>(
          value: _period,
          semanticLabel: 'Period',
          options: [for (final p in FoodPeriod.values) (p, '${p.name[0].toUpperCase()}${p.name.substring(1)}')],
          onChanged: (p) => _set(p, _anchor),
        ),
        const SizedBox(height: 6),
        Row(children: [
          _navButton(LucideIcons.chevronLeft, 'Previous $_name', () => _move(-1)),
          Expanded(child: Text(_label, textAlign: TextAlign.center, style: AppText.cardTitle)),
          _navButton(LucideIcons.chevronRight, 'Next $_name', _current ? null : () => _move(1)),
        ]),
        const SizedBox(height: 4),
        FutureBuilder<List<Object?>>(
          future: _data,
          builder: (context, snapshot) {
            final d = snapshot.data;
            if (d == null) return const SizedBox.shrink();
            final rows = d[0] as List<(MealSlot, double)>;
            final na = d[1] as int;
            final days = d[2] as List<(DateTime, double)>;
            final target = (d[3] as DailyTargets?)?.kcal;
            final total = days.fold(0.0, (t, e) => t + e.$2);
            final logged = days.where((e) => e.$2 > 0).length;
            final naNote = na == 0
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                        na == 1 ? "1 entry without calories isn't counted." : "$na entries without calories aren't counted.",
                        style: AppText.caption),
                  );
            if (_period == FoodPeriod.month) {
              return FoodMonthCards(d[5] as FoodMonth, today: _today, target: target, note: naNote);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_period == FoodPeriod.day)
                FoodDayCard(totals: d[4] as Map<Nutrient, NutrientTotal>, targets: d[3] as DailyTargets?)
              else
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Daily average', style: AppText.bodySmall),
                          AppStat(formatAmount(logged == 0 ? total : total / logged), unit: 'kcal', size: 34),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        const Text('Week total', style: AppText.bodySmall),
                        Text('${formatAmount(total)} kcal', style: AppText.cardTitle),
                      ]),
                    ]),
                    _chart(days, target),
                    if (target != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('Dashed line: Calorie Target (${formatAmount(target.toDouble())})', style: AppText.caption),
                      ),
                  ]),
                ),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('By Meal Slot', style: AppText.cardTitle),
                  const SizedBox(height: 12),
                  if (rows.isEmpty)
                    const Text('Nothing logged in this period', style: AppText.bodySmall)
                  else
                    for (final (i, (slot, kcal)) in rows.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      _slotRow(slot.name, kcal, kcal / rows.fold(0.0, (s, r) => s + r.$2), _slotColors[i % _slotColors.length]),
                    ],
                  ?naNote,
                ]),
              ),
            ]);
          },
        ),
      ]);

  Widget _slotRow(String name, double kcal, double share, Color color) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          Text.rich(TextSpan(style: const TextStyle(fontSize: 14, color: AppColors.inkMuted), children: [
            TextSpan(text: '${formatAmount(kcal)} kcal · '),
            TextSpan(
                text: '${(share * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
          ])),
        ]),
        const SizedBox(height: 6),
        AppProgressBar(share, color: color, track: AppColors.divider, height: 8),
      ]);
}
