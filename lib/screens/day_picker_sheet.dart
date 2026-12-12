import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'ui.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December', //
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// A month grid with a dot on each day that has food. Returns a day up to [today]; null when dismissed.
Future<DateTime?> showDayPicker(BuildContext context, AppLayer app,
        {required DateTime selected, required DateTime today}) =>
    showAppSheet<DateTime>(context, (_) => _DayPicker(app: app, selected: selected, today: today));

class _DayPicker extends StatefulWidget {
  const _DayPicker({required this.app, required this.selected, required this.today});

  final AppLayer app;
  final DateTime selected;
  final DateTime today;

  @override
  State<_DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<_DayPicker> {
  late DateTime _month = DateTime(widget.selected.year, widget.selected.month);
  late Future<List<FoodDay>> _logged = widget.app.foodLog.month(_month);

  void _move(int by) => setState(() {
        _month = DateTime(_month.year, _month.month + by);
        _logged = widget.app.foodLog.month(_month);
      });

  @override
  Widget build(BuildContext context) {
    final start = weekStartDay(context);
    final lead = (_month.weekday - start + 7) % 7;
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final last = !DateTime(_month.year, _month.month + 1).isBefore(DateTime(widget.today.year, widget.today.month + 1));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Pick a day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Row(children: [
        AppIconButton(icon: LucideIcons.chevronLeft, tooltip: 'Previous month', onPressed: () => _move(-1)),
        Expanded(
          child: Text('${_months[_month.month - 1]} ${_month.year}',
              textAlign: TextAlign.center, style: AppText.cardTitle),
        ),
        AppIconButton(
            icon: LucideIcons.chevronRight,
            tooltip: 'Next month',
            color: last ? AppColors.placeholder : null,
            onPressed: last ? null : () => _move(1)),
      ]),
      const SizedBox(height: 4),
      Row(children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(_weekdays[(start - 1 + i) % 7], style: AppText.label.copyWith(fontSize: 12)),
            ),
          ),
      ]),
      const SizedBox(height: 4),
      FutureBuilder<List<FoodDay>>(
        future: _logged,
        builder: (context, snapshot) {
          final logged = {for (final d in snapshot.data ?? const <FoodDay>[]) d.day};
          return Column(children: [
            for (var row = 0; row < (lead + count + 6) ~/ 7; row++)
              Row(children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: () {
                      final n = row * 7 + col - lead + 1;
                      if (n < 1 || n > count) return const SizedBox(height: 44);
                      final day = DateTime(_month.year, _month.month, n);
                      return _cell(day, logged.contains(day));
                    }(),
                  ),
              ]),
          ]);
        },
      ),
      const SizedBox(height: 8),
      Row(children: [
        _dot(),
        const SizedBox(width: 6),
        const Text('Food logged', style: AppText.caption),
      ]),
      const SizedBox(height: 12),
      AppButton('Go to today', kind: AppButtonKind.tint, onPressed: () => Navigator.pop(context, widget.today)),
    ]);
  }

  Widget _dot() => Container(
      width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle));

  Widget _cell(DateTime day, bool logged) {
    final selected = day == widget.selected;
    final future = day.isAfter(widget.today);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: !future,
      label: '${day.day} ${_months[day.month - 1]}${logged ? ', food logged' : ''}',
      excludeSemantics: true,
      onTap: future ? null : () => Navigator.pop(context, day),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: future ? null : () => Navigator.pop(context, day),
        child: Container(
          height: 44,
          decoration: selected
              ? BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.input))
              : null,
          child: Stack(alignment: Alignment.center, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${day.day}',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? const Color(0xFFFFFFFF)
                          : future
                              ? AppColors.placeholder
                              : AppColors.ink)),
            ),
            if (logged && !selected) Positioned(bottom: 3, child: _dot()),
          ]),
        ),
      ),
    );
  }
}
