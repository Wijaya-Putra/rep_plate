import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'meal_slot_sheet.dart';
import 'ui.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Copies a meal of the last days into the empty Meal Slot [slot] of [day].
Future<void> showCopyMeal(BuildContext context, AppLayer app,
    {required DateTime day, required int slot, required DateTime today}) async {
  final recent = await app.foodLog.recentDays(day);
  final slots = await app.foodLog.mealSlots();
  final used = {for (final e in await app.foodLog.entries(day)) e.slotId};
  if (recent.isEmpty || !context.mounted) return;
  await showAppSheet<void>(
    context,
    (_) => _CopyMeal(
        app: app,
        day: day,
        today: today,
        recent: recent,
        targets: [for (final s in slots) if (!used.contains(s.id)) s],
        target: slot),
  );
}

class _CopyMeal extends StatefulWidget {
  const _CopyMeal(
      {required this.app,
      required this.day,
      required this.today,
      required this.recent,
      required this.targets,
      required this.target});

  final AppLayer app;
  final DateTime day;
  final DateTime today;
  final List<FoodDay> recent;

  /// The empty Meal Slots of [day].
  final List<MealSlot> targets;
  final int target;

  @override
  State<_CopyMeal> createState() => _CopyMealState();
}

class _CopyMealState extends State<_CopyMeal> {
  late int _target = widget.target;
  late FoodDay _from = widget.recent.first;
  late int _slot = _defaultSlot();
  bool _saving = false;

  /// The same Meal Slot as the target, else the first meal of the day.
  int _defaultSlot() =>
      _from.groups.any((g) => g.$1.id == _target) ? _target : _from.groups.first.$1.id;

  DateTime _daysAgo(int n) => DateTime(widget.today.year, widget.today.month, widget.today.day - n);

  String _chip(DateTime d) => d == _daysAgo(1) ? 'Yesterday' : '${_weekdays[d.weekday - 1]} ${d.day}';

  String _into(MealSlot s) {
    final day = widget.day == widget.today
        ? 'today'
        : widget.day == _daysAgo(1)
            ? 'yesterday'
            : formatDayMonth(widget.day);
    return '${s.name} · $day';
  }

  Future<void> _copy() async {
    if (_saving) return; // a second tap would copy twice
    _saving = true;
    await widget.app.foodLog.copyMeal(from: _from.day, fromSlot: _slot, to: widget.day, toSlot: _target);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final count = _from.groups.firstWhere((g) => g.$1.id == _slot).$2.length;
    final target = widget.targets.firstWhere((s) => s.id == _target);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Copy a meal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [for (final d in widget.recent) _dayChip(d)]),
      ),
      const SizedBox(height: 8),
      for (final (i, (slot, entries)) in _from.groups.indexed) _meal(i, slot, entries),
      const SizedBox(height: 10),
      const Text('Copy into', style: AppText.label),
      const SizedBox(height: 6),
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {
            final s = await pickOne<int>(context, 'Copy into', [for (final s in widget.targets) (s.id, _into(s))]);
            if (s != null && mounted) setState(() => _target = s);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(14, 6, 12, 6),
            decoration: BoxDecoration(
                border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.input)),
            child: Row(children: [
              Expanded(child: Text(_into(target), style: AppText.input)),
              const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.inkMuted),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      AppButton(count == 1 ? 'Copy 1 food' : 'Copy $count foods', onPressed: _copy),
    ]);
  }

  Widget _dayChip(FoodDay d) {
    final selected = d.day == _from.day;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() {
            _from = d;
            _slot = _defaultSlot();
          }),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
                color: selected ? AppColors.primaryTint : AppColors.card,
                border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                borderRadius: BorderRadius.circular(22)),
            child: Center(
              widthFactor: 1,
              child: Text(_chip(d.day),
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: selected ? AppColors.primaryDark : AppColors.ink)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _meal(int i, MealSlot slot, List<FoodLogEntry> entries) {
    final selected = slot.id == _slot;
    final kcal = entries.fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0));
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _slot = slot.id),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.divider))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(slot.name, style: AppText.body.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text('${entries.map((e) => e.foodName).join(', ')} · ${formatAmount(kcal)} kcal',
                    style: AppText.bodySmall),
              ]),
            ),
            const SizedBox(width: 14),
            RadioDot(selected),
          ]),
        ),
      ),
    );
  }
}
