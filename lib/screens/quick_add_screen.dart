import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// Quick add: typed calories with no Food, or edits and deletes [entry] when given.
/// A new one pops with its name and the [AddedEntry].
class QuickAddScreen extends StatefulWidget {
  const QuickAddScreen({super.key, required this.app, this.entry, this.day, this.slot, this.now, this.addSugar = false});

  /// Opened by an "Add sugar" link: the Sugar field has the focus.
  final bool addSugar;

  final AppLayer app;
  final FoodLogEntry? entry;

  /// The day to log on (default today). The time of day is the current time.
  final DateTime? day;

  /// The Meal Slot to start with (default from the time of day).
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;

  @override
  State<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<QuickAddScreen> {
  static const _macros = [(Nutrient.proteinG, 'Protein'), (Nutrient.carbohydrateG, 'Carbs'), (Nutrient.fatG, 'Fat')];

  final _form = GlobalKey<ShadFormState>();
  late final _name = TextEditingController(
      text: widget.entry?.foodName == defaultQuickAddName ? null : widget.entry?.foodName);
  late final _values = {
    for (final n in [Nutrient.energyKcal, for (final (n, _) in _macros) n, Nutrient.sugarG])
      n: TextEditingController(text: plainNumber(widget.entry?.per100g[n])),
  };
  late final DateTime _now = widget.now ?? DateTime.now();
  late DateTime _at = widget.entry?.at ?? _newAt;
  List<MealSlot> _slots = [];
  late int? _slot = widget.entry?.slotId ?? widget.slot;
  bool _saving = false;

  DateTime get _newAt {
    final d = widget.day ?? _now;
    return DateTime(d.year, d.month, d.day, _now.hour, _now.minute);
  }

  String get _slotName => _slots.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  @override
  void initState() {
    super.initState();
    widget.app.foodLog.mealSlots().then((s) {
      if (!mounted) return;
      setState(() {
        _slots = s;
        _slot ??= defaultSlotFor(_now, s);
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickSlot() async {
    final id = await pickOne<int>(context, 'Meal Slot', [for (final s in _slots) (s.id, s.name)], selected: _slot);
    if (id != null && mounted) setState(() => _slot = id);
  }

  Future<void> _pickDay() async {
    final today = DateTime(_now.year, _now.month, _now.day);
    final d = await pickDate(context,
        title: 'Day', initial: _at, first: DateTime(2020), last: _at.isAfter(today) ? _at : today);
    if (d != null && mounted) setState(() => _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute));
  }

  Future<void> _save() async {
    if (_saving || _slot == null || !_form.currentState!.validate()) return;
    _saving = true; // A second tap must not log a second entry.
    final totals = {
      for (final MapEntry(key: n, value: c) in _values.entries)
        if (c.text.trim().isNotEmpty) n: parseNumber(c.text)!,
    };
    final log = widget.app.foodLog;
    final entry = widget.entry;
    if (entry == null) {
      final slot = _slot!;
      final name = _name.text.trim();
      final id = await log.quickAdd(name, totals, at: _at, slot: slot);
      if (mounted) {
        Navigator.of(context)
            .pop<(String, AddedEntry)>((name.isEmpty ? defaultQuickAddName : name, (id: id, slot: slot)));
      }
    } else {
      await log.updateQuickAdd(entry.id, _name.text, totals, at: _at, slot: _slot!);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    await widget.app.foodLog.delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _macro(Nutrient n, String label, {String placeholder = '0', bool autofocus = false}) => appFormField(label, _values[n]!,
      unit: 'g', placeholder: placeholder, autofocus: autofocus, keyboardType: decimalKeyboard, validator: (s) {
        if (s.trim().isEmpty) return null;
        final v = parseNumber(s);
        return v != null && v >= 0 && v <= 10000 ? null : 'Enter 0 to ${thousands(10000)}';
      });

  @override
  Widget build(BuildContext context) {
    final editing = widget.entry != null;
    final slot = PickerField(label: 'Meal Slot', value: _slotName, onTap: _pickSlot);
    return AppPage(
      title: editing ? 'Edit entry' : 'Quick add',
      close: !editing,
      footer: AppButton(editing ? 'Save changes' : 'Add to $_slotName', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text("For when you only know the calories, like a meal out. It won't be saved as a food.",
              style: TextStyle(fontSize: 14, height: 20 / 14, color: AppColors.inkMuted)),
          const SizedBox(height: 14),
          appFormField('Calories', _values[Nutrient.energyKcal]!,
              unit: 'kcal', placeholder: '0', keyboardType: decimalKeyboard, validator: (s) {
            final v = parseNumber(s);
            return v != null && v > 0 && v <= 100000 ? null : 'Enter calories above 0';
          }),
          const SizedBox(height: 14),
          appFormField('Name', _name, placeholder: 'Optional, e.g. Wedding buffet'),
          const SizedBox(height: 16),
          const Text('Macros (optional)', style: AppText.label),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, (n, label)) in _macros.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _macro(n, label)),
            ],
          ]),
          const SizedBox(height: 14),
          // Blank is N/A, not 0 g: the day then says "Sugar incomplete".
          _macro(Nutrient.sugarG, 'Sugar (optional)', placeholder: 'N/A', autofocus: widget.addSugar),
          const SizedBox(height: 14),
          if (!editing)
            slot
          else ...[
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: slot),
              const SizedBox(width: 10),
              Expanded(child: PickerField(label: 'Day', value: dayWord(_at, _now), onTap: _pickDay)),
            ]),
            const SizedBox(height: 14),
            DeleteRow('Delete entry', onTap: _delete),
          ],
        ]),
      ),
    );
  }
}
