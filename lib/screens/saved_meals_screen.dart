import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_log_screen.dart';
import 'meal_slot_sheet.dart';
import 'sheets.dart';
import 'ui.dart';

/// "390 kcal", or N/A when no Food has a known value.
String _kcal(Iterable<SavedMealItem> items) {
  final total = totalsOf(items.map((i) => i.amounts))[Nutrient.energyKcal]!;
  return total.valueCount == 0 ? 'N/A' : '${formatAmount(total.sum)} kcal';
}

/// "150 g · 390 kcal".
String _line(SavedMealItem i) => '${formatAmount(i.grams)} g · ${_kcal([i])}';

/// Returns the name of the saved meal; null when closed without saving.
Future<String?> openSavedMealForm(BuildContext context, AppLayer app, SavedMeal? meal, {List<SavedMealItem> items = const []}) =>
    pushScreen<String>(context, SavedMealForm(app: app, meal: meal, items: items));

/// The entries of one logged Saved Meal: (entry id, Food id) each.
typedef MealLogged = void Function(SavedMeal meal, int slot, List<(int, int)> entries);

/// Logs [meal] without the items at [skip], and reports the new entries to [onLogged].
Future<void> _logMeal(AppLayer app, SavedMeal meal,
    {required DateTime at, required int slot, Set<int> skip = const {}, MealLogged? onLogged}) async {
  final ids = await app.savedMeals.log(meal.id, at: at, slot: slot, skip: skip);
  if (onLogged == null) return;
  final foods = [
    for (final (n, i) in meal.items.indexed)
      if (!skip.contains(n)) i.food.id,
  ];
  onLogged(meal, slot, [for (final (n, id) in ids.indexed) (id, foods[n])]);
}

/// List, create, edit, delete and log Saved Meals.
/// Logs on [day] (default today) into the Meal Slot [slot] (default from the time of day).
/// With [onLogged], the caller shows what was logged; else this screen does.
class SavedMealsScreen extends StatelessWidget {
  const SavedMealsScreen({super.key, required this.app, this.day, this.slot, this.now, this.onLogged, this.embedded = false});

  /// True: only the list, for a tab of [FoodsScreen].
  final bool embedded;

  final AppLayer app;
  final DateTime? day;
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;
  final MealLogged? onLogged;

  /// Logs the whole meal in one step.
  Future<void> _log(BuildContext context, SavedMeal meal) async {
    final slots = await app.foodLog.mealSlots();
    final time = now ?? DateTime.now();
    final d = day ?? time;
    final id = slot ?? defaultSlotFor(time, slots);
    await _logMeal(app, meal,
        at: DateTime(d.year, d.month, d.day, time.hour, time.minute), slot: id, onLogged: onLogged);
    if (onLogged == null && context.mounted) {
      showToast(context, 'Logged ${meal.name} to ${slots.firstWhere((s) => s.id == id).name}');
    }
  }

  Future<void> _ask(BuildContext context, SavedMeal meal) =>
      showLogSavedMeal(context, app, meal, day: day, slot: slot, now: now, onLogged: onLogged);

  String get _dayName {
    final word = dayWord(day ?? now ?? DateTime.now(), now ?? DateTime.now());
    return word == 'Today' || word == 'Yesterday' ? word.toLowerCase() : word;
  }

  @override
  Widget build(BuildContext context) {
    final list = _list(context);
    if (embedded) return list;
    return AppPage(
      title: 'Saved Meals',
      actions: [AppIconButton(icon: LucideIcons.plus, tooltip: 'New Saved Meal', onPressed: () => openSavedMealForm(context, app, null))],
      body: list,
    );
  }

  Widget _list(BuildContext context) => ListenableBuilder(
      listenable: app,
      builder: (_, _) => FutureBuilder(
        future: app.savedMeals.all(),
        builder: (_, snapshot) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final m in snapshot.data ?? <SavedMeal>[])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
                  child: Row(children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _ask(context, m),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m.name, style: AppText.cardTitle.copyWith(fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(m.items.map((i) => i.food.name).join(', '), style: AppText.bodySmall),
                          const SizedBox(height: 6),
                          Text(_kcal(m.items), style: AppText.cardTitle.copyWith(fontSize: 14)),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppButton('Log',
                        kind: AppButtonKind.tint,
                        small: true,
                        expand: false,
                        onPressed: m.items.isEmpty ? null : () => _log(context, m)),
                    AppIconButton(
                        icon: LucideIcons.ellipsis,
                        tooltip: '${m.name} options',
                        onPressed: () => showSavedMealOptions(context, app, m, log: () => _ask(context, m))),
                  ]),
                ),
              ),
            Text('Tap Log to add a whole meal to $_dayName in one step.',
                style: const TextStyle(fontSize: 13, height: 18 / 13, color: AppColors.inkMuted)),
          ],
        ),
      ),
    );
}

/// Log, edit Foods, rename or delete [meal]. [log] replaces the plain "Log this meal".
Future<void> showSavedMealOptions(BuildContext context, AppLayer app, SavedMeal meal, {VoidCallback? log}) =>
    showAppSheet<void>(
      context,
      (sheet) {
        Widget option(String title, IconData icon, VoidCallback onTap, {bool destructive = false}) => AppTile(
            title: title,
            icon: icon,
            destructive: destructive,
            trailing: const SizedBox.shrink(),
            onTap: () {
              Navigator.pop(sheet);
              onTap();
            });
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(meal.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('${meal.items.length} food${meal.items.length == 1 ? '' : 's'} · ${_kcal(meal.items)}',
              style: AppText.bodySmall),
          const SizedBox(height: 8),
          AppGroup(children: [
            option('Log this meal', LucideIcons.plus, log ?? () => showLogSavedMeal(context, app, meal)),
            option('Edit foods', LucideIcons.pencil, () => openSavedMealForm(context, app, meal)),
            option('Rename', LucideIcons.textCursorInput, () async {
              final name = await showInputSheet(context, title: 'Rename Saved Meal', label: 'Name', initial: meal.name);
              if (name != null) await app.savedMeals.rename(meal.id, name);
            }),
            option('Delete Saved Meal', LucideIcons.trash2, destructive: true, () async {
              final ok = await confirmDialog(context,
                  title: 'Delete ${meal.name}?',
                  body: 'Entries already logged stay.',
                  confirm: 'Delete',
                  destructive: true);
              if (ok) await app.savedMeals.delete(meal.id);
            }),
          ]),
        ]);
      },
    );

/// Logs [meal] without the unticked Foods, into a chosen Meal Slot and day.
Future<void> showLogSavedMeal(BuildContext context, AppLayer app, SavedMeal meal,
    {DateTime? day, int? slot, DateTime? now, MealLogged? onLogged}) async {
  final slots = await app.foodLog.mealSlots();
  if (!context.mounted) return;
  final added = await showAppSheet<String>(context,
      (_) => _LogSavedMeal(app: app, meal: meal, slots: slots, day: day, slot: slot, now: now, onLogged: onLogged));
  if (added != null && onLogged == null && context.mounted) showToast(context, 'Logged ${meal.name} to $added');
}

/// Pops with the name of the Meal Slot it logged into.
class _LogSavedMeal extends StatefulWidget {
  const _LogSavedMeal(
      {required this.app, required this.meal, required this.slots, this.day, this.slot, this.now, this.onLogged});

  final DateTime? day;
  final int? slot;
  final DateTime? now;
  final MealLogged? onLogged;

  final AppLayer app;
  final SavedMeal meal;
  final List<MealSlot> slots;

  @override
  State<_LogSavedMeal> createState() => _LogSavedMealState();
}

class _LogSavedMealState extends State<_LogSavedMeal> {
  late final _now = widget.now ?? DateTime.now();
  final _skip = <int>{};
  late DateTime _day = widget.day ?? _now;
  late int _slot = widget.slot ?? defaultSlotFor(_now, widget.slots);
  bool _saving = false;

  late List<MealSlot> _slots = widget.slots;
  String get _slotName => _slots.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  DateTime get _at => DateTime(_day.year, _day.month, _day.day, _now.hour, _now.minute);

  @override
  void initState() {
    super.initState();
    widget.app.addListener(_reloadSlots);
  }

  @override
  void dispose() {
    widget.app.removeListener(_reloadSlots);
    super.dispose();
  }

  /// "Edit Meal Slots" in the picker can rename or remove the chosen one.
  Future<void> _reloadSlots() async {
    final slots = await widget.app.foodLog.mealSlots();
    if (!mounted) return;
    setState(() {
      _slots = slots;
      if (!slots.any((s) => s.id == _slot)) _slot = defaultSlotFor(_now, slots);
    });
  }

  Future<void> _pickSlot() async {
    final id = await pickMealSlot(context, widget.app, day: _at, selected: _slot);
    if (id != null && mounted) setState(() => _slot = id);
  }

  Future<void> _pickDay() async {
    final d = await pickDate(context, title: 'Day', initial: _day, first: DateTime(2020), last: _day.isAfter(_now) ? _day : _now);
    if (d != null && mounted) setState(() => _day = d);
  }

  Future<void> _add() async {
    if (_saving) return;
    _saving = true;
    final name = _slotName;
    await _logMeal(widget.app, widget.meal, at: _at, slot: _slot, skip: _skip, onLogged: widget.onLogged);
    if (mounted) Navigator.pop(context, name);
  }

  void _toggle(int n) => setState(() => _skip.contains(n) ? _skip.remove(n) : _skip.add(n));

  @override
  Widget build(BuildContext context) {
    final items = widget.meal.items;
    final ticked = [
      for (final (n, i) in items.indexed)
        if (!_skip.contains(n)) i,
    ];
    final total = totalsOf(ticked.map((i) => i.amounts))[Nutrient.energyKcal]!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Log ${widget.meal.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      const Text("Untick anything you didn't eat this time", style: AppText.bodySmall),
      const SizedBox(height: 8),
      for (final (n, i) in items.indexed)
        MergeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggle(n),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(border: n == 0 ? null : const Border(top: BorderSide(color: AppColors.divider))),
              child: Row(children: [
                ShadCheckbox(value: !_skip.contains(n), onChanged: (_) => _toggle(n)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(i.food.name, style: AppText.body),
                    const SizedBox(height: 2),
                    Text(_line(i), style: AppText.bodySmall),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      const SizedBox(height: 10),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: PickerField(label: 'Meal Slot', value: _slotName, onTap: _pickSlot)),
        const SizedBox(width: 10),
        Expanded(child: PickerField(label: 'Day', value: dayWord(_day, _now), onTap: _pickDay)),
      ]),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Expanded(child: Text('${ticked.length} of ${items.length} foods', style: AppText.cardTitle)),
        AppStat(total.valueCount == 0 && ticked.isNotEmpty ? 'N/A' : formatAmount(total.sum),
            unit: 'kcal', size: 28),
      ]),
      const SizedBox(height: 12),
      AppButton('Add to $_slotName', onPressed: ticked.isEmpty ? null : _add),
    ]);
  }
}

/// Creates a Saved Meal that starts with [items], or edits [meal].
class SavedMealForm extends StatefulWidget {
  const SavedMealForm({super.key, required this.app, this.meal, this.items = const []});

  final AppLayer app;
  final SavedMeal? meal;
  final List<SavedMealItem> items;

  @override
  State<SavedMealForm> createState() => _SavedMealFormState();
}

class _SavedMealFormState extends State<SavedMealForm> {
  late final _name = TextEditingController(text: widget.meal?.name);
  late final _items = [...widget.meal?.items ?? widget.items];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Asks for the grams of [food]; null when cancelled or not a number above 0.
  Future<double?> _askGrams(Food food, double grams) async {
    final text = await showInputSheet(context,
        title: food.name, label: 'Grams', initial: plainNumber(grams), keyboardType: decimalKeyboard);
    final value = parseNumber(text);
    return value != null && value > 0 ? value : null;
  }

  Future<void> _addFood() async {
    final picks = await widget.app.foodLog.foodPicks();
    if (!mounted) return;
    final pick = await pickOne<FoodPick>(context, 'Add food', [for (final p in picks) (p, p.food.name)]);
    if (pick == null || !mounted) return;
    final grams = await _askGrams(pick.food, pick.grams);
    if (grams != null && mounted) setState(() => _items.add(SavedMealItem(pick.food, grams)));
  }

  Future<void> _editGrams(int n) async {
    final food = _items[n].food;
    final grams = await _askGrams(food, _items[n].grams);
    if (grams != null && mounted) setState(() => _items[n] = SavedMealItem(food, grams));
  }

  /// Takes over today's amount of each Food that was logged today; other Foods stay.
  Future<void> _fromToday() async {
    final today = await widget.app.savedMeals.itemsLoggedOn(DateTime.now());
    if (!mounted) return;
    if (today.isEmpty) return showToast(context, 'Nothing logged today');
    setState(() {
      _items.removeWhere((i) => today.any((t) => t.food.id == i.food.id));
      _items.addAll(today);
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || _items.isEmpty) {
      return showToast(context, name.isEmpty ? 'Enter a name' : 'Add a food');
    }
    final list = [for (final i in _items) (i.food.id, i.grams)];
    final meal = widget.meal;
    if (meal == null) {
      await widget.app.savedMeals.create(name, list);
    } else {
      await widget.app.savedMeals.update(meal.id, name, list);
    }
    if (mounted) Navigator.pop(context, name);
  }

  Widget _link(String label, VoidCallback onTap, {double inset = 0}) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.symmetric(horizontal: inset),
            alignment: Alignment.centerLeft,
            child: Text(label, style: AppText.cardTitle.copyWith(color: AppColors.primaryDark)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final totals = totalsOf(_items.map((i) => i.amounts));
    return AppPage(
      title: widget.meal == null ? 'New Saved Meal' : 'Edit Saved Meal',
      close: true,
      footer: AppButton('Save meal', onPressed: _save),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppField(label: 'Name', controller: _name, placeholder: 'Name'),
        const SizedBox(height: 14),
        const AppSectionLabel('Foods in this meal'),
        const SizedBox(height: 6),
        AppGroup(children: [
          for (final (n, i) in _items.indexed)
            Row(children: [
              Expanded(
                child: AppTile(
                    title: i.food.name, subtitle: _line(i), trailing: const SizedBox.shrink(), onTap: () => _editGrams(n)),
              ),
              AppIconButton(
                  icon: LucideIcons.x,
                  tooltip: 'Remove ${i.food.name}',
                  onPressed: () => setState(() => _items.removeAt(n))),
              const SizedBox(width: 4),
            ]),
          _link('+ Add food', _addFood, inset: 16),
        ]),
        const SizedBox(height: 10),
        // The totals go in as "per 100 g" of 100 g.
        EntrySummary(
            title: 'Whole meal',
            grams: 100,
            per100g: {
              for (final t in totals.entries)
                if (t.value.valueCount > 0 || _items.isEmpty) t.key: t.value.sum,
            }),
        const SizedBox(height: 6),
        _link('Or build it from what you logged today', _fromToday),
      ]),
    );
  }
}
