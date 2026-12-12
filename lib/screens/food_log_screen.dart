import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_form_screen.dart';
import 'serving_form_screen.dart';
import 'ui.dart';

double? parseNumber(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

String _plain(double v) => v.toString().replaceAll(RegExp(r'\.0$'), '');

/// Default Meal Slot ids are the indexes of [defaultMealSlots]; falls back to the first slot.
int defaultSlotFor(DateTime t, List<MealSlot> slots) {
  final id = switch (t.hour) { < 10 => 0, < 15 => 1, >= 18 && < 22 => 2, _ => 3 };
  return slots.any((s) => s.id == id) ? id : slots.first.id;
}

/// "Today", "Yesterday" or a date, for [d] seen from [now].
String dayWord(DateTime d, DateTime now) {
  final diff = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inDays;
  return switch (diff) { 0 => 'Today', 1 => 'Yesterday', _ => formatDate(d) };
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

/// The "This entry" card: energy and Protein / Carbs / Fat for [grams] of a Food with [per100g].
class EntrySummary extends StatelessWidget {
  const EntrySummary({super.key, required this.per100g, required this.grams});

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
          const Expanded(child: Text('This entry', style: AppText.cardTitle)),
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
  late final _grams = TextEditingController(text: widget.entry == null ? null : _plain(widget.entry!.grams));
  late final _count = TextEditingController(text: widget.entry?.serving == null ? '1' : _plain(widget.entry!.serving!.count));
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
  Serving? _serving;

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
    if (widget.food != null) {
      widget.app.nutrition.servings(widget.food!).then((s) {
        if (mounted) setState(() => _servings = s);
      });
    }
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
    if (c == null) return null;
    if (_editing) return widget.entry!.grams / widget.entry!.serving!.count * c;
    return _serving == null ? null : _serving!.grams * c;
  }

  String get _slotName => _slotList.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  Future<void> _newServing() async {
    final food = _food!;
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
    if (byServing && !_editing && _servings.isEmpty) return _newServing();
    setState(() {
      _byServing = byServing;
      if (byServing) _serving ??= _servings.firstOrNull;
    });
  }

  Future<void> _pickServing() async {
    final i = await pickOne<int>(context, 'Serving size', [
      for (final (i, s) in _servings.indexed) (i, '${s.name} = ${formatAmount(s.grams)} g · ${s.weighed ? 'weighed' : 'guessed'}'),
    ]);
    if (i != null) setState(() => _serving = _servings[i]);
  }

  Future<void> _pickSlot() async {
    final id = await pickOne<int>(context, 'Meal Slot', [for (final s in _slotList) (s.id, s.name)]);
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
    final foods = await widget.app.nutrition.foods();
    if (mounted) setState(() => _food = foods.where((f) => f.id == _food!.id).firstOrNull ?? _food);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _slot == null) return;
    final log = widget.app.foodLog;
    final entry = widget.entry;
    if (entry == null) {
      final slot = _slot!;
      final id = _byServing
          ? await log.logServing(_food!, _serving!, count: parseNumber(_count.text)!, at: _at, slot: slot)
          : await log.log(_food!, grams: parseNumber(_grams.text)!, at: _at, slot: slot);
      if (mounted) await Navigator.of(context).maybePop<AddedEntry>((id: id, slot: slot));
      return;
    } else if (_byServing) {
      await log.updateServingCount(entry.id, count: parseNumber(_count.text)!, at: _at, slot: _slot!);
    } else {
      await log.update(entry.id, grams: parseNumber(_grams.text)!, at: _at, slot: _slot!);
    }
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _delete() async {
    await widget.app.foodLog.delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final kcal = _per100g[Nutrient.energyKcal];
    final per100 = kcal == null ? 'N/A per 100 g' : '${formatAmount(kcal)} kcal per 100 g';
    final subtitle = _editing ? 'Logged ${dayWord(_at, _now).toLowerCase()} at ${formatTime(_at)} · $per100' : per100;
    String? positive(String s, double max, String message) {
      final v = parseNumber(s);
      return v == null || v <= 0 || v > max ? message : null;
    }

    final measure = !_editing || widget.entry!.serving != null;
    final countField = appFormField('Amount', _count,
        unit: 'serving', keyboardType: decimalKeyboard, validator: (s) => positive(s, 100, 'Enter a number from 0 to 100'));
    final gramsField = appFormField('Amount', _grams,
        unit: 'g',
        keyboardType: decimalKeyboard,
        autofocus: !_editing,
        validator: (s) => positive(s, 10000, 'Enter grams from 0 to 10000'));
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
            if (_editing)
              _byServing ? countField : gramsField
            else ...[
              if (_byServing && _serving != null) ...[
                PickerField(
                    label: 'Serving size',
                    value: '${_serving!.name} = ${formatAmount(_serving!.grams)} g',
                    onTap: _pickServing),
                const SizedBox(height: 14),
              ],
              _Stepper(
                  controller: _byServing ? _count : _grams,
                  unit: _byServing ? 'serving' : 'g',
                  step: _byServing ? 0.5 : 10,
                  validator: _byServing
                      ? (s) => positive(s, 100, 'Enter a number from 0 to 100')
                      : (s) => positive(s, 10000, 'Enter grams from 0 to 10000')),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _newServing,
                child: Container(
                  height: 44,
                  alignment: Alignment.centerLeft,
                  child: Text('+ Save as a serving size',
                      style: AppText.label.copyWith(fontSize: 14, color: AppColors.primaryDark)),
                ),
              ),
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
            EntrySummary(per100g: _per100g, grams: _totalGrams),
            if (_editing) ...[
              const SizedBox(height: 14),
              Semantics(
                button: true,
                child: GestureDetector(
                  onTap: _delete,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.input)),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(LucideIcons.trash2, size: 20, color: AppColors.destructive),
                      SizedBox(width: 8),
                      Text('Delete entry', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.destructive)),
                    ]),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Amount row: minus button, big number input with unit, plus button.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.controller, required this.unit, required this.step, required this.validator});

  final TextEditingController controller;
  final String unit;
  final double step;
  final String? Function(String) validator;

  void _bump(double by) {
    final v = (parseNumber(controller.text) ?? 0) + by;
    controller.text = _plain(v < 0 ? 0 : v);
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
    final name = unit == 'g' ? 'grams' : 'servings';
    final s = _plain(step);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Amount', style: AppText.label),
      const SizedBox(height: 6),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _button(LucideIcons.minus, '$s $name less', -step),
        const SizedBox(width: 10),
        Expanded(
          child: ShadInputFormField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: decimalKeyboard,
            validator: validator,
            constraints: const BoxConstraints(minHeight: 52),
            style: AppText.stat.copyWith(fontSize: 28),
            trailing: Text(unit, style: AppText.body.copyWith(fontSize: 16, color: AppColors.inkMuted, fontWeight: FontWeight.w400)),
          ),
        ),
        const SizedBox(width: 10),
        _button(LucideIcons.plus, '$s $name more', step),
      ]),
    ]);
  }
}
