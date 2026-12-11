import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';
import 'serving_form_screen.dart';
import 'ui.dart';

double? parseNumber(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

/// Starts logging: pick or create a Food, then enter the amount.
class LogFoodButton extends StatelessWidget {
  const LogFoodButton({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => ShadButton(
        leading: const Icon(LucideIcons.plus),
        onPressed: () => pushScreen<void>(context, FoodPickerScreen(app: app)),
        child: const Text('Log food'),
      );
}

/// Logs [food], or edits and deletes [entry] when given.
class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, required this.app, required this.foodName, this.food, this.entry})
      : assert((food == null) != (entry == null));

  final AppLayer app;
  final String foodName;
  final Food? food;
  final FoodLogEntry? entry;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final _form = GlobalKey<ShadFormState>();
  late final _grams = TextEditingController(
      text: widget.entry?.grams.toString().replaceAll(RegExp(r'\.0$'), ''));
  late DateTime _at = widget.entry?.at ?? DateTime.now();
  late final _slots = widget.app.foodLog.mealSlots();

  /// Null until the user picks one: then the default comes from the time of day.
  late int? _slot = widget.entry?.slotId;

  /// Default Meal Slot ids are the indexes of [defaultMealSlots]; falls back to the first slot.
  static int _slotFor(DateTime t, List<MealSlot> slots) {
    final id = switch (t.hour) { < 10 => 0, < 15 => 1, >= 18 && < 22 => 2, _ => 3 };
    return slots.any((s) => s.id == id) ? id : slots.first.id;
  }

  final _count = TextEditingController(text: '1');
  List<Serving> _servings = [];

  /// Null: log in grams.
  Serving? _serving;

  @override
  void initState() {
    super.initState();
    if (widget.food != null) {
      widget.app.nutrition.servings(widget.food!).then((s) {
        if (mounted) setState(() => _servings = s);
      });
    }
  }

  Future<void> _addServing() async {
    final s = await pushScreen<Serving>(context, ServingFormScreen(app: widget.app, food: widget.food!));
    if (s != null && mounted) setState(() => (_servings = [..._servings, s], _serving = s));
  }

  @override
  void dispose() {
    _grams.dispose();
    _count.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await pickDate(context, title: 'Date', initial: _at, first: DateTime(2020), last: DateTime(2100));
    if (d != null) setState(() => _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute));
  }

  Future<void> _pickTime() async {
    final t = await pickTime(context, _at);
    if (t != null) setState(() => _at = DateTime(_at.year, _at.month, _at.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _slot == null) return;
    final entry = widget.entry;
    if (_serving != null) {
      await widget.app.foodLog
          .logServing(widget.food!, _serving!, count: parseNumber(_count.text)!, at: _at, slot: _slot!);
    } else if (entry == null) {
      await widget.app.foodLog.log(widget.food!, grams: parseNumber(_grams.text)!, at: _at, slot: _slot!);
    } else {
      await widget.app.foodLog.update(entry.id, grams: parseNumber(_grams.text)!, at: _at, slot: _slot!);
    }
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _delete() async {
    await widget.app.foodLog.delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return AppPage(
      title: widget.foodName,
      actions: [
        if (widget.entry != null) AppIconButton(icon: LucideIcons.trash2, tooltip: 'Delete entry', onPressed: _delete),
      ],
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.food != null) ...[
              Row(children: [
                Expanded(
                  child: ShadSelect<int>(
                    // Servings only grow, so the index is a stable value. -1 is grams.
                    key: ValueKey(_serving),
                    initialValue: _serving == null ? -1 : _servings.indexOf(_serving!),
                    minWidth: 200,
                    selectedOptionBuilder: (context, i) => Text(i < 0 ? 'Grams (weighed)' : _servingLabel(_servings[i])),
                    options: [
                      const ShadOption(value: -1, child: Text('Grams (weighed)')),
                      for (final (i, s) in _servings.indexed) ShadOption(value: i, child: Text(_servingLabel(s))),
                    ],
                    onChanged: (i) => setState(() => _serving = i == null || i < 0 ? null : _servings[i]),
                  ),
                ),
                AppIconButton(icon: LucideIcons.plus, tooltip: 'Add Serving', onPressed: _addServing),
              ]),
              gap,
            ],
            if (_serving != null)
              ShadInputFormField(
                controller: _count,
                label: const Text('Number of Servings'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (s) {
                  final v = parseNumber(s);
                  return v == null || v <= 0 || v > 100 ? 'Enter a number from 0 to 100' : null;
                },
              )
            else
              ShadInputFormField(
                controller: _grams,
                autofocus: widget.entry == null,
                label: const Text('Amount (g)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (s) {
                  final v = parseNumber(s);
                  return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to 10000' : null;
                },
              ),
            gap,
            Row(children: [
              Expanded(
                child: ShadButton.outline(
                  leading: const Icon(LucideIcons.calendar),
                  onPressed: _pickDate,
                  child: Text(formatDate(_at)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ShadButton.outline(
                  leading: const Icon(LucideIcons.clock),
                  onPressed: _pickTime,
                  child: Text(formatTime(_at)),
                ),
              ),
            ]),
            gap,
            FutureBuilder(
              future: _slots,
              builder: (context, snapshot) {
                final slots = snapshot.data;
                if (slots == null) return const SizedBox.shrink();
                _slot ??= _slotFor(DateTime.now(), slots);
                return ShadSelect<int>(
                  initialValue: _slot,
                  minWidth: 200,
                  placeholder: const Text('Meal Slot'),
                  selectedOptionBuilder: (context, id) => Text(slots.firstWhere((s) => s.id == id).name),
                  options: [for (final s in slots) ShadOption(value: s.id, child: Text(s.name))],
                  onChanged: (id) => setState(() => _slot = id),
                );
              },
            ),
            gap,
            ShadButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }

  String _servingLabel(Serving s) =>
      '${s.name} = ${formatAmount(s.grams)} g · ${s.weighed ? 'weighed' : 'guessed'}';
}
