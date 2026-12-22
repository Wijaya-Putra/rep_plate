import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_form_screen.dart';
import 'serving_form_screen.dart';
import 'ui.dart';


/// Default Meal Slot ids are the indexes of [defaultMealSlots]; falls back to the first slot.
int defaultSlotFor(DateTime t, List<MealSlot> slots) {
  final id = switch (t.hour) { < 10 => 0, < 15 => 1, >= 18 && < 22 => 2, _ => 3 };
  return slots.any((s) => s.id == id) ? id : slots.first.id;
}

/// "Today", "Yesterday" or a date, for [d] seen from [now].
String dayWord(DateTime d, DateTime now) {
  final diff = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inDays;
  return switch (diff) { 0 => 'Today', 1 => 'Yesterday', _ => longDate(d) };
}

/// [dayWord] inside a sentence: "today", "yesterday" or a date.
String dayInSentence(DateTime d, DateTime now) {
  final word = dayWord(d, now);
  return word == 'Today' || word == 'Yesterday' ? word.toLowerCase() : word;
}

/// "85 g · 162 kcal" for a Serving of a Food with [per100g]. The weight is exact, as the user typed it: "37.5 g".
String servingLine(Serving s, Nutrients per100g) {
  final kcal = per100g[Nutrient.energyKcal];
  // Two decimals: the Serving of a logged entry comes from a division.
  final grams = exactNumber(double.parse(s.grams.toStringAsFixed(2)));
  return '$grams g · ${kcal == null ? 'N/A' : '${formatAmount(kcal * s.grams / 100)} kcal'}';
}

/// White "Delete ..." button at the end of an edit screen.
class DeleteRow extends StatelessWidget {
  const DeleteRow(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 48,
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.input)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(LucideIcons.trash2, size: 20, color: AppColors.destructive),
              const SizedBox(width: 8),
              fitLabel(Text(label,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.destructive))),
            ]),
          ),
        ),
      );
}

/// Label above a 48 px input with an optional [unit]; validated by the enclosing [ShadForm].
Widget appFormField(
  String label,
  TextEditingController controller, {
  String? unit,
  String? placeholder,
  TextInputType? keyboardType,
  String? Function(String)? validator,
  bool autofocus = false,
  ValueChanged<String>? onChanged,
}) =>
    ShadInputFormField(
      controller: controller,
      label: Text(label, style: AppText.label),
      placeholder: placeholder == null ? null : Text(placeholder),
      keyboardType: keyboardType,
      validator: validator,
      autofocus: autofocus,
      onChanged: onChanged,
      trailing: unit == null ? null : Text(unit, style: AppText.body.copyWith(fontSize: 14, color: AppColors.inkMuted, fontWeight: FontWeight.w400)),
    );

const decimalKeyboard = TextInputType.numberWithOptions(decimal: true);

/// A label above a white 48 px box that opens a picker (Meal Slot, Day).
class PickerField extends StatelessWidget {
  const PickerField({super.key, required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '$label: $value',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              height: 48,
              padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
              decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadius.input)),
              child: Row(children: [
                Expanded(child: Text(value, style: AppText.input, overflow: TextOverflow.ellipsis)),
                const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.inkFaint),
              ]),
            ),
          ),
        ),
      ]);
}

/// The energy card ("This entry"): energy and Protein / Carbs / Fat for [grams] of a Food with [per100g].
class EntrySummary extends StatelessWidget {
  const EntrySummary({super.key, required this.per100g, required this.grams, this.title = 'This entry'});

  final String title;

  final Nutrients per100g;
  final double? grams;

  @override
  Widget build(BuildContext context) {
    String amount(Nutrient n, {String unit = ''}) {
      final v = per100g[n];
      if (v == null) return 'N/A';
      if (grams == null) return '-';
      return '${formatAmount(v * grams! / 100)}$unit';
    }

    Widget macro(String label, Nutrient n) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppText.caption),
            const SizedBox(height: 2),
            AppStat(amount(n), unit: per100g[n] == null ? null : 'g', size: 24),
          ]),
        );
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(title, style: AppText.cardTitle)),
          AppStat(amount(Nutrient.energyKcal), unit: per100g[Nutrient.energyKcal] == null ? null : 'kcal', size: 32),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: Row(children: [
            macro('Protein', Nutrient.proteinG),
            const SizedBox(width: 10),
            macro('Carbs', Nutrient.carbohydrateG),
            const SizedBox(width: 10),
            macro('Fat', Nutrient.fatG),
          ]),
        ),
      ]),
    );
  }
}

/// Starts logging: pick or create a Food, then enter the amount.
class LogFoodButton extends StatelessWidget {
  const LogFoodButton({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => ShadButton(
        leading: const Icon(LucideIcons.plus),
        onPressed: () => pushScreen<void>(context, FoodPickerScreen(app: app)),
        child: fitLabel(const Text('Log food')),
      );
}

/// What [EntryScreen] pops with after it logged a Food: the entry id and its Meal Slot.
typedef AddedEntry = ({int id, int slot});

/// Logs [food] (Log food), or edits and deletes [entry] (Edit entry) when given.
class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, required this.app, required this.foodName, this.food, this.entry, this.day, this.slot, this.now})
      : assert((food == null) != (entry == null));

  final AppLayer app;
  final String foodName;
  final Food? food;
  final FoodLogEntry? entry;

  /// The day to log on (default today). The time of day is the current time.
  final DateTime? day;

  /// The Meal Slot to start with (default from the time of day).
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _form = GlobalKey<ShadFormState>();
  late final _grams = TextEditingController(text: widget.entry == null ? null : plainNumber(widget.entry!.grams));
  late final _count = TextEditingController(text: widget.entry?.serving == null ? '1' : plainNumber(widget.entry!.serving!.count));
  late final DateTime _now = widget.now ?? DateTime.now();
  late Food? _food = widget.food;
  late DateTime _at = widget.entry?.at ?? DateTime(_now.year, _now.month, _now.day, _now.hour, _now.minute);
  late final _slots = widget.app.foodLog.mealSlots();
  List<MealSlot> _slotList = [];
  List<Serving> _servings = [];

  /// Null until loaded or picked: then the default comes from the time of day.
  late int? _slot = widget.entry?.slotId ?? widget.slot;

  /// True: measure by Servings (Log: the chosen [_serving]; Edit: the entry's own Serving).
  late bool _byServing = widget.entry?.serving != null;
  late Serving? _serving = _own;

  /// Edit entry: the Food of the entry; null when it was deleted.
  Food? _entryFood;

  /// Edit entry: the Serving that the entry was logged in, from its own copy.
  late final Serving? _own = switch (widget.entry) {
    FoodLogEntry(:final grams, serving: final s?) => Serving(-1, s.name, grams / s.count, s.weighed),
    _ => null,
  };

  /// Log food only: an amount in steps of 100 g, logged in grams.
  static const _hundred = Serving(0, '100 g', 100, true);

  Nutrients get _per100g => _food?.per100g ?? widget.entry!.per100g;
  bool get _editing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _grams.addListener(_refresh);
    _count.addListener(_refresh);
    _slots.then((s) {
      if (!mounted) return;
      setState(() {
        _slotList = s;
        _slot ??= defaultSlotFor(_now, s);
      });
    });
    _loadServings();
  }

  Future<void> _loadServings() async {
    var food = _food;
    final id = widget.entry?.foodId;
    if (id != null) food = (await widget.app.nutrition.foods()).where((f) => f.id == id).firstOrNull;
    final list = food == null ? <Serving>[] : await widget.app.nutrition.servings(food);
    if (!mounted) return;
    final own = _own;
    setState(() {
      if (_editing) _entryFood = food;
      _servings = [
        ?own,
        ...list.where((s) => own == null || s.name != own.name || s.grams != own.grams),
      ];
    });
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _grams.dispose();
    _count.dispose();
    super.dispose();
  }

  /// Grams the form describes now; null when the number is not valid.
  double? get _totalGrams {
    if (!_byServing) return parseNumber(_grams.text);
    final c = parseNumber(_count.text);
    return c == null || _serving == null ? null : _serving!.grams * c;
  }

  String get _slotName => _slotList.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  Future<void> _newServing() async {
    final food = (_food ?? _entryFood)!;
    final s = await pushScreen<Serving>(
        context, ServingFormScreen(app: widget.app, food: food, grams: _byServing ? null : parseNumber(_grams.text)));
    if (s != null && mounted) {
      setState(() {
        _servings = [..._servings, s];
        _serving = s;
        _byServing = true;
      });
    }
  }

  Future<void> _setMode(bool byServing) async {
    if (byServing && _servings.isEmpty) return _newServing();
    setState(() {
      _byServing = byServing;
      if (byServing) _serving ??= _servings.firstOrNull;
    });
  }

  Future<void> _pickSlot() async {
    final id = await pickOne<int>(context, 'Meal Slot', [for (final s in _slotList) (s.id, s.name)], selected: _slot);
    if (id != null) setState(() => _slot = id);
  }

  Future<void> _pickDay() async {
    final today = DateTime(_now.year, _now.month, _now.day);
    final d = await pickDate(context,
        title: 'Day', initial: _at, first: DateTime(2020), last: _at.isAfter(today) ? _at : today);
    if (d != null) setState(() => _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute));
  }

  Future<void> _editFood() async {
    await pushScreen<void>(context, FoodFormScreen(app: widget.app, food: _food));
    final food = (await widget.app.nutrition.foods()).where((f) => f.id == _food!.id).firstOrNull;
    if (!mounted) return;
    if (food == null) return Navigator.of(context).pop(); // Deleted.
    final picked = _serving?.id;
    setState(() => _food = food);
    await _loadServings();
    if (mounted && picked != _hundred.id) setState(() => _serving = _servings.where((s) => s.id == picked).firstOrNull);
    if (mounted && _byServing) setState(() => _serving ??= _servings.firstOrNull);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _slot == null) return;
    final log = widget.app.foodLog;
    final entry = widget.entry;
    if (entry == null) {
      final slot = _slot!;
      final id = _byServing && _serving!.id != _hundred.id
          ? await log.logServing(_food!, _serving!, count: parseNumber(_count.text)!, at: _at, slot: slot)
          : await log.log(_food!, grams: _totalGrams!, at: _at, slot: slot);
      if (mounted) await Navigator.of(context).maybePop<AddedEntry>((id: id, slot: slot));
      return;
    } else if (_byServing) {
      await log.updateServingCount(entry.id,
          count: parseNumber(_count.text)!, at: _at, slot: _slot!, serving: _serving);
    } else {
      await log.update(entry.id, grams: parseNumber(_grams.text)!, at: _at, slot: _slot!);
    }
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _delete() async {
    await widget.app.foodLog.delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _link(String label, VoidCallback onTap, {double inset = 0}) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(horizontal: inset),
            alignment: Alignment.centerLeft,
            child: Text(label, style: AppText.label.copyWith(fontSize: 14, color: AppColors.primaryDark)),
          ),
        ),
      );

  /// One radio row of the Serving list.
  Widget _servingRow(Serving v) {
    final on = v.id == _serving?.id;
    // The "100 g" row is its own weight.
    final line = servingLine(v, _per100g);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      child: AppTile(
        title: v.name,
        subtitle: v.id == _hundred.id ? line.split(' · ').last : line,
        trailing: Icon(on ? LucideIcons.circleDot : LucideIcons.circle,
            size: 22, color: on ? AppColors.primary : AppColors.inkFaint),
        onTap: () => setState(() => _serving = v),
      ),
    );
  }

  /// "2 potong · 170 g" and the energy of it.
  Widget _servingSummary() {
    final count = parseNumber(_count.text);
    final grams = _totalGrams;
    final kcal = _per100g[Nutrient.energyKcal];
    final name = _serving?.name ?? '';
    final amount = count == null || grams == null
        ? '-'
        : '${name.startsWith('1 ') ? '${exactNumber(count)} ${name.substring(2)}' : '${exactNumber(count)} × $name'}'
            ' · ${formatAmount(grams)} g';
    return AppCard(
      child: Row(children: [
        Expanded(child: Text(amount, style: AppText.cardTitle)),
        const SizedBox(width: 10),
        AppStat(kcal == null ? 'N/A' : (grams == null ? '-' : formatAmount(kcal * grams / 100)),
            unit: kcal == null ? null : 'kcal', size: 32),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kcal = _per100g[Nutrient.energyKcal];
    final per100 = kcal == null ? 'N/A per 100 g' : '${formatAmount(kcal)} kcal per 100 g';
    final subtitle = _editing ? 'Logged ${dayInSentence(_at, _now)} at ${formatTime(_at)} · $per100' : per100;
    String? positive(String s, double max, String message) {
      final v = parseNumber(s);
      return v == null || v <= 0 || v > max ? message : null;
    }

    final measure = !_editing || _own != null || _entryFood != null;
    return AppPage(
      title: _editing ? 'Edit entry' : 'Log food',
      actions: [
        if (!_editing) AppIconButton(icon: LucideIcons.pencil, tooltip: 'Edit food', onPressed: _editFood),
      ],
      footer: AppButton(_editing ? 'Save changes' : 'Add to $_slotName', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(widget.foodName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.24)),
            const SizedBox(height: 2),
            Text(subtitle, style: AppText.bodySmall.copyWith(fontSize: 14)),
            if (measure) ...[
              const SizedBox(height: 14),
              AppSegmented<bool>(
                  value: _byServing,
                  semanticLabel: 'Measure by',
                  options: const [(true, 'Servings'), (false, 'Grams')],
                  onChanged: _setMode),
            ],
            const SizedBox(height: 14),
            if (_byServing) ...[
              AppGroup(children: [
                for (final v in [..._servings, if (!_editing) _hundred]) _servingRow(v),
                _link('+ New serving size', _newServing, inset: 16),
              ]),
              const SizedBox(height: 14),
              _Stepper(
                  controller: _count,
                  step: 0.5,
                  validator: (s) => positive(s, 100, 'Enter a number from 0 to 100')),
            ] else if (_editing)
              appFormField('Amount', _grams,
                  unit: 'g',
                  keyboardType: decimalKeyboard,
                  validator: (s) => positive(s, 10000, 'Enter grams from 0 to ${thousands(10000)}'))
            else ...[
              _Stepper(
                  controller: _grams,
                  unit: 'g',
                  step: 10,
                  validator: (s) => positive(s, 10000, 'Enter grams from 0 to ${thousands(10000)}')),
              const SizedBox(height: 10),
              _PortionChips(usual: _food?.usualGrams, onPick: (g) => _grams.text = plainNumber(g)),
              _link('+ Save as a serving size', _newServing),
            ],
            const SizedBox(height: 14),
            if (_editing)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: PickerField(label: 'Meal Slot', value: _slotName, onTap: _pickSlot)),
                const SizedBox(width: 10),
                Expanded(child: PickerField(label: 'Day', value: dayWord(_at, _now), onTap: _pickDay)),
              ])
            else
              PickerField(label: 'Meal Slot', value: _slotName, onTap: _pickSlot),
            const SizedBox(height: 14),
            if (_byServing && !_editing)
              _servingSummary()
            else
              EntrySummary(per100g: _per100g, grams: _totalGrams),
            if (_editing) ...[
              const SizedBox(height: 14),
              DeleteRow('Delete entry', onTap: _delete),
            ],
          ],
        ),
      ),
    );
  }
}

/// Amount row: minus button, big number input, plus button. Grams have the [unit] in the input;
/// servings have no unit and sit in one "How many?" line.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.controller, this.unit, required this.step, required this.validator});

  final TextEditingController controller;
  final String? unit;
  final double step;
  final String? Function(String) validator;

  void _bump(double by) {
    final v = (parseNumber(controller.text) ?? 0) + by;
    controller.text = plainNumber(v < 0 ? 0 : v);
  }

  Widget _button(IconData icon, String label, double by) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: () => _bump(by),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: AppColors.card,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.input)),
            child: Icon(icon, size: 22, color: AppColors.ink),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final input = ShadInputFormField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: decimalKeyboard,
      validator: validator,
      constraints: const BoxConstraints(minHeight: 52),
      style: AppText.stat.copyWith(fontSize: 28),
      trailing: unit == null
          ? null
          : Text(unit!, style: AppText.body.copyWith(fontSize: 16, color: AppColors.inkMuted, fontWeight: FontWeight.w400)),
    );
    final less = _button(LucideIcons.minus, unit == null ? 'Half a serving less' : '${plainNumber(step)} grams less', -step);
    final more = _button(LucideIcons.plus, unit == null ? 'Half a serving more' : '${plainNumber(step)} grams more', step);
    const gap = SizedBox(width: 10);
    if (unit == null) {
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Expanded(child: SizedBox(height: 52, child: Align(alignment: Alignment.centerLeft, child: Text('How many?', style: AppText.label)))),
        gap, less, gap,
        SizedBox(width: 80, child: input),
        gap, more,
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Amount', style: AppText.label),
      const SizedBox(height: 6),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [less, gap, Expanded(child: input), gap, more]),
    ]);
  }
}

/// Tap-to-fill amounts for Log food: the Food's Usual portion first, then common grams.
class _PortionChips extends StatelessWidget {
  const _PortionChips({required this.usual, required this.onPick});

  final double? usual;
  final ValueChanged<double> onPick;

  static const _common = [50.0, 100.0, 150.0, 200.0];

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, double g) => Semantics(
          button: true,
          child: GestureDetector(
            onTap: () => onPick(g),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                  color: AppColors.primaryTint, borderRadius: BorderRadius.circular(AppRadius.input)),
              // As wide as the text: an alignment on the box would fill the whole line.
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(label,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryInk)),
              ),
            ),
          ),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      if (usual != null) chip('Usual ${exactNumber(usual!)} g', usual!),
      for (final g in _common) chip('${plainNumber(g)} g', g),
    ]);
  }
}
