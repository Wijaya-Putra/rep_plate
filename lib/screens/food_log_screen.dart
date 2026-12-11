import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';

double? parseNumber(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

/// Today's nutrient totals and Food Log Entries, for the Today screen.
class TodayFoodSection extends StatelessWidget {
  const TodayFoodSection({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return FutureBuilder(
      future: Future.wait(
          [app.foodLog.dayTotals(today), app.foodLog.entries(today), app.foodLog.mealSlots()]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final totals = snapshot.data![0] as Map<Nutrient, NutrientTotal>;
        final entries = snapshot.data![1] as List<FoodLogEntry>;
        final slots = snapshot.data![2] as List<MealSlot>;
        final text = Theme.of(context).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                    subtitle: Text('${formatAmount(e.grams)} g · '
                        '${TimeOfDay.fromDateTime(e.at).format(context)}'),
                    trailing: Text(e.amount(Nutrient.energyKcal) == null
                        ? 'N/A'
                        : '${formatAmount(e.amount(Nutrient.energyKcal)!)} kcal'),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => EntryScreen(app: app, foodName: e.foodName, entry: e),
                    )),
                  ),
              ],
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

  @override
  void dispose() {
    _grams.dispose();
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
    final grams = parseNumber(_grams.text)!;
    final entry = widget.entry;
    if (entry == null) {
      await widget.app.foodLog.log(widget.food!, grams: grams, at: _at, slot: _slot!);
    } else {
      await widget.app.foodLog.update(entry.id, grams: grams, at: _at, slot: _slot!);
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
