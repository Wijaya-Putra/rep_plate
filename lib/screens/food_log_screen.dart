import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';
import 'serving_form_screen.dart';

double? parseNumber(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

/// Today's nutrient totals and Food Log Entries, for the Today screen.
class TodayFoodSection extends StatelessWidget {
  const TodayFoodSection({super.key, required this.app});

  final AppLayer app;

  Future<void> _copyDay(BuildContext context, DateTime today) async {
    final from = await showDatePicker(
      context: context,
      helpText: 'Copy entries from',
      initialDate: today.subtract(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (from == null) return;
    await app.foodLog.copyDay(from: from, to: today);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return FutureBuilder(
      future: Future.wait(
          [app.foodLog.dayTotals(today), app.foodLog.entries(today), app.foodLog.dayLine(today),
           app.foodLog.mealSlots()]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final totals = snapshot.data![0] as Map<Nutrient, NutrientTotal>;
        final entries = snapshot.data![1] as List<FoodLogEntry>;
        final slots = snapshot.data![3] as List<MealSlot>;
        final text = Theme.of(context).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(snapshot.data![2] as String, textAlign: TextAlign.center, style: text.titleMedium),
            const SizedBox(height: 16),
            Text('Nutrients', style: text.titleMedium),
            for (final t in totals.values)
              if (t.nutrient.core || t.valueCount > 0)
                Row(children: [Expanded(child: Text(t.nutrient.label)), Text('$t')]),
            for (final slot in slots)
              if (entries.any((e) => e.slotId == slot.id)) ...[
                const SizedBox(height: 16),
                Text(slot.name, style: text.titleMedium),
                for (final e in entries.where((e) => e.slotId == slot.id))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.foodName),
                    subtitle: Text('${e.amountText} · '
                        '${TimeOfDay.fromDateTime(e.at).format(context)}\n'
                        '${e.accuracy.level.label} accuracy: ${e.accuracy.reason}'),
                    isThreeLine: true,
                    trailing: Text(e.amount(Nutrient.energyKcal) == null
                        ? 'N/A'
                        : '${formatAmount(e.amount(Nutrient.energyKcal)!)} kcal'),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => EntryScreen(app: app, foodName: e.foodName, entry: e),
                    )),
                  ),
              ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.content_copy),
              label: const Text('Copy entries from another day'),
              onPressed: () => _copyDay(context, today),
            ),
          ],
        );
      },
    );
  }
}

/// Starts logging: pick or create a Food, then enter the amount.
class LogFoodButton extends StatelessWidget {
  const LogFoodButton({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Log food'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => FoodPickerScreen(app: app),
        )),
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
  final _form = GlobalKey<FormState>();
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
    final s = await Navigator.of(context)
        .push<Serving>(MaterialPageRoute(builder: (_) => ServingFormScreen(app: widget.app, food: widget.food!)));
    if (s != null && mounted) setState(() => (_servings = [..._servings, s], _serving = s));
  }

  @override
  void dispose() {
    _grams.dispose();
    _count.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context, initialDate: _at, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) setState(() => _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute));
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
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
    final local = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.foodName),
        actions: [
          if (widget.entry != null)
            IconButton(icon: const Icon(Icons.delete), tooltip: 'Delete entry', onPressed: _delete),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.food != null) ...[
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<Serving?>(
                    key: ValueKey(_serving),
                    initialValue: _serving,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Log in'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Grams (weighed)')),
                      for (final s in _servings)
                        DropdownMenuItem(
                          value: s,
                          child: Text('${s.name} = ${formatAmount(s.grams)} g · '
                              '${s.weighed ? 'weighed' : 'guessed'}'),
                        ),
                    ],
                    onChanged: (s) => setState(() => _serving = s),
                  ),
                ),
                IconButton(icon: const Icon(Icons.add), tooltip: 'Add Serving', onPressed: _addServing),
              ]),
              gap,
            ],
            if (_serving != null)
              TextFormField(
                controller: _count,
                decoration: const InputDecoration(labelText: 'Number of Servings'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (s) {
                  final v = parseNumber(s);
                  return v == null || v <= 0 || v > 100 ? 'Enter a number from 0 to 100' : null;
                },
              )
            else
              TextFormField(
                controller: _grams,
                autofocus: widget.entry == null,
                decoration: const InputDecoration(labelText: 'Amount (g)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (s) {
                  final v = parseNumber(s);
                  return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to 10000' : null;
                },
              ),
            gap,
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(local.formatMediumDate(_at)),
                  onPressed: _pickDate,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.schedule),
                  label: Text(TimeOfDay.fromDateTime(_at).format(context)),
                  onPressed: _pickTime,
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
                return DropdownButtonFormField<int>(
                  initialValue: _slot,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Meal Slot'),
                  items: [for (final s in slots) DropdownMenuItem(value: s.id, child: Text(s.name))],
                  onChanged: (id) => setState(() => _slot = id),
                );
              },
            ),
            gap,
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
