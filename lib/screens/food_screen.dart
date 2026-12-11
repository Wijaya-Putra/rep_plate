import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../dates.dart';
import 'food_form_screen.dart';
import 'food_log_screen.dart';
import 'meal_slots_screen.dart';
import 'saved_meals_screen.dart';
import 'ui.dart';

/// Food tab: a Daily / Stats toggle over a month of days. Add a view by adding an entry to [_views].
class FoodTab extends StatefulWidget {
  const FoodTab({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for "today".
  final DateTime? now;

  @override
  State<FoodTab> createState() => _FoodTabState();
}

class _FoodTabState extends State<FoodTab> {
  String _view = 'daily';

  late final _views = <String, (String, Widget Function())>{
    'daily': ('Daily', () => FoodDaily(app: widget.app, now: widget.now)),
    'stats': ('Stats', () => FoodStats(app: widget.app, now: widget.now)),
  };

  void _push(Widget screen) => pushScreen<void>(context, screen);

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Food',
        actions: [
          ShadIconButton.ghost(
              icon: const Icon(LucideIcons.settings2),
              onPressed: () => _push(MealSlotsScreen(app: widget.app))),
          ShadIconButton.ghost(
              icon: const Icon(LucideIcons.bookmark),
              onPressed: () => _push(SavedMealsScreen(app: widget.app))),
          ShadIconButton.ghost(
              icon: const Icon(LucideIcons.plus),
              onPressed: () => _push(FoodPickerScreen(app: widget.app))),
        ],
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ShadTabs<String>(
              value: _view,
              onChanged: (v) => setState(() => _view = v),
              tabs: [for (final e in _views.entries) ShadTab(value: e.key, child: Text(e.value.$1))],
            ),
          ),
          Expanded(child: _views[_view]!.$2()),
        ]),
      );
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December', //
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Days of one month, newest first. Today starts expanded, older days collapsed.
class FoodDaily extends StatefulWidget {
  const FoodDaily({super.key, required this.app, this.now});

  final AppLayer app;
  final DateTime? now;

  @override
  State<FoodDaily> createState() => _FoodDailyState();
}

class _FoodDailyState extends State<FoodDaily> {
  late final DateTime _today = dateOnly(widget.now ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);

  /// Days the user tapped; each one flips its default.
  final _flipped = <DateTime>{};

  void _move(int by) => setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final theme = ShadTheme.of(context);
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        ShadIconButton.ghost(icon: const Icon(LucideIcons.chevronLeft), onPressed: () => _move(-1)),
        SizedBox(
          width: 160,
          child: Text('${_months[_month.month - 1]} ${_month.year}',
              textAlign: TextAlign.center, style: theme.textTheme.large),
        ),
        ShadIconButton.ghost(icon: const Icon(LucideIcons.chevronRight), onPressed: () => _move(1)),
      ]),
      Expanded(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) => FutureBuilder<List<FoodDay>>(
            future: app.foodLog.month(_month),
            builder: (context, snapshot) {
              final days = snapshot.data;
              if (days == null) return const SizedBox.shrink();
              if (days.isEmpty) return const Center(child: Text('Nothing logged this month'));
              return ListView(padding: const EdgeInsets.all(12), children: [
                for (final d in days) _DayCard(app: app, day: d, expanded: (d.day == _today) != _flipped.contains(d.day),
                    onToggle: () => setState(() => _flipped.contains(d.day) ? _flipped.remove(d.day) : _flipped.add(d.day))),
              ]);
            },
          ),
        ),
      ),
    ]);
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.app, required this.day, required this.expanded, required this.onToggle});

  final AppLayer app;
  final FoodDay day;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final d = day.day;
    String t(Nutrient n) => '${day.totals[n]}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ShadCard(
        padding: EdgeInsets.zero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1].substring(0, 3)}',
                        style: theme.textTheme.large),
                    Text(t(Nutrient.energyKcal), style: theme.textTheme.p),
                    Text('P ${t(Nutrient.proteinG)} · C ${t(Nutrient.carbohydrateG)} · F ${t(Nutrient.fatG)}',
                        style: theme.textTheme.muted),
                  ]),
                ),
                Icon(expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18),
              ]),
            ),
          ),
          if (expanded)
            for (final (slot, entries) in day.groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Text(slot.name, style: theme.textTheme.small),
              ),
              for (final e in entries)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => pushScreen<void>(context, EntryScreen(app: app, foodName: e.foodName, entry: e)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(e.foodName),
                          Text('${e.amountText} · ${formatTime(e.at)}',
                              style: theme.textTheme.muted),
                        ]),
                      ),
                      Text(e.amount(Nutrient.energyKcal) == null
                          ? 'N/A'
                          : '${formatAmount(e.amount(Nutrient.energyKcal)!)} kcal'),
                    ]),
                  ),
                ),
            ],
        ]),
      ),
    );
  }
}

const _sliceColors = [
  Color(0xFF2563EB), Color(0xFF16A34A), Color(0xFFF59E0B), Color(0xFFDC2626),
  Color(0xFF9333EA), Color(0xFF0891B2), Color(0xFFDB2777), Color(0xFF65A30D), //
];

/// Pie chart and ranked list of kcal per Meal Slot for a day, week or month.
class FoodStats extends StatefulWidget {
  const FoodStats({super.key, required this.app, this.now});

  final AppLayer app;
  final DateTime? now;

  @override
  State<FoodStats> createState() => _FoodStatsState();
}

class _FoodStatsState extends State<FoodStats> {
  FoodPeriod _period = FoodPeriod.day;
  late DateTime _anchor = widget.now ?? DateTime.now();

  void _move(int by) => setState(() => _anchor = switch (_period) {
        FoodPeriod.day => DateTime(_anchor.year, _anchor.month, _anchor.day + by),
        FoodPeriod.week => DateTime(_anchor.year, _anchor.month, _anchor.day + 7 * by),
        FoodPeriod.month => DateTime(_anchor.year, _anchor.month + by, 1),
      });

  String get _label {
    final d = _anchor;
    String day(DateTime x) => '${x.day} ${_months[x.month - 1].substring(0, 3)} ${x.year}';
    return switch (_period) {
      FoodPeriod.day => day(d),
      FoodPeriod.week => () {
          final mon = DateTime(d.year, d.month, d.day - (d.weekday - 1));
          return '${day(mon)} - ${day(DateTime(mon.year, mon.month, mon.day + 6))}';
        }(),
      FoodPeriod.month => '${_months[d.month - 1]} ${d.year}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final theme = ShadTheme.of(context);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ShadTabs<FoodPeriod>(
          value: _period,
          onChanged: (v) => setState(() => _period = v),
          tabs: [
            for (final p in FoodPeriod.values)
              ShadTab(value: p, child: Text('${p.name[0].toUpperCase()}${p.name.substring(1)}')),
          ],
        ),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        ShadIconButton.ghost(icon: const Icon(LucideIcons.chevronLeft), onPressed: () => _move(-1)),
        SizedBox(width: 240, child: Text(_label, textAlign: TextAlign.center, style: theme.textTheme.large)),
        ShadIconButton.ghost(icon: const Icon(LucideIcons.chevronRight), onPressed: () => _move(1)),
      ]),
      Expanded(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) => FutureBuilder<(List<(MealSlot, double)>, int)>(
            future: Future.wait([app.foodLog.kcalBySlot(_period, _anchor), app.foodLog.naEnergyCount(_period, _anchor)])
                .then((r) => (r[0] as List<(MealSlot, double)>, r[1] as int)),
            builder: (context, snapshot) {
              final rows = snapshot.data?.$1;
              final na = snapshot.data?.$2 ?? 0;
              if (rows == null) return const SizedBox.shrink();
              if (rows.isEmpty) return Center(child: Text(na > 0 ? '$na N/A left out' : 'Nothing logged in this period'));
              final total = rows.fold(0.0, (s, r) => s + r.$2);
              return ListView(padding: const EdgeInsets.all(12), children: [
                SizedBox(
                  height: 200,
                  child: PieChart(PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      for (final (i, r) in rows.indexed)
                        PieChartSectionData(
                            value: r.$2, color: _sliceColors[i % _sliceColors.length], title: '', radius: 50),
                    ],
                  )),
                ),
                const SizedBox(height: 12),
                for (final (i, r) in rows.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Container(width: 12, height: 12, color: _sliceColors[i % _sliceColors.length]),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r.$1.name, style: theme.textTheme.p)),
                      Text('${(r.$2 / total * 100).round()} %', style: theme.textTheme.muted),
                      SizedBox(
                          width: 90,
                          child: Text('${formatAmount(r.$2)} kcal', textAlign: TextAlign.end, style: theme.textTheme.p)),
                    ]),
                  ),
                if (na > 0) Text('$na N/A left out', style: theme.textTheme.muted),
              ]);
            },
          ),
        ),
      ),
    ]);
  }
}
