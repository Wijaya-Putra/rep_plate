import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_log_screen.dart';
import 'barcode_screen.dart';
import 'label_prompt_screen.dart';

/// Lists the user's Foods; tap one to log it, or create a new one.
class FoodPickerScreen extends StatelessWidget {
  const FoodPickerScreen({super.key, required this.app});

  final AppLayer app;

  void _log(BuildContext context, Food food) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => EntryScreen(app: app, foodName: food.name, food: food),
      ));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Food'), actions: [
        IconButton(
          icon: const Icon(Icons.qr_code_scanner),
          tooltip: 'Scan barcode',
          onPressed: () async {
            final food = await Navigator.of(context)
                .push<Food>(MaterialPageRoute(builder: (_) => BarcodeScreen(app: app)));
            if (food != null && context.mounted) _log(context, food);
          },
        ),
        IconButton(
          icon: const Icon(Icons.document_scanner),
          tooltip: 'Add from label photo',
          onPressed: () async {
            final food = await Navigator.of(context)
                .push<Food>(MaterialPageRoute(builder: (_) => LabelPromptScreen(app: app)));
            if (food != null && context.mounted) _log(context, food);
          },
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Food'),
        onPressed: () async {
          final food = await Navigator.of(context)
              .push<Food>(MaterialPageRoute(builder: (_) => FoodFormScreen(app: app)));
          if (food != null && context.mounted) _log(context, food);
        },
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder(
          future: Future.wait([app.foodLog.recentFoods(limit: 5), app.nutrition.foods()]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final [recent, foods] = snapshot.data!;
            if (foods.isEmpty) return const Center(child: Text('No Foods yet. Create one.'));
            final text = Theme.of(context).textTheme;
            return ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              if (recent.isNotEmpty) ...[
                _header('Recent', text),
                for (final f in recent) _tile(context, f),
                _header('All Foods', text),
              ],
              for (final f in foods) _tile(context, f),
            ]);
          },
        ),
      ),
    );
  }

  Widget _header(String label, TextTheme text) =>
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text(label, style: text.titleSmall));

  Widget _tile(BuildContext context, Food f) => ListTile(
        title: Text(f.name),
        subtitle: Text(f.per100g[Nutrient.energyKcal] == null
            ? 'N/A per 100 g'
            : '${formatAmount(f.per100g[Nutrient.energyKcal]!)} kcal per 100 g'),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Edit Food',
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => FoodFormScreen(app: app, food: f))),
        ),
        onTap: () => _log(context, f),
      );
}

/// Creates a Food by hand, or edits [food]. An empty nutrient field is N/A. Pops with the new Food.
class FoodFormScreen extends StatefulWidget {
  const FoodFormScreen({super.key, required this.app, this.food, this.draft});

  final AppLayer app;
  final Food? food;

  /// Unsaved values to start a new Food from (the id is unused).
  final Food? draft;

  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: (widget.food ?? widget.draft)?.name);
  late final _values = {
    for (final n in Nutrient.values)
      n: TextEditingController(text: switch ((widget.food ?? widget.draft)?.per100g[n]) {
        null => '',
        final v => v.toString().replaceAll(RegExp(r'\.0$'), ''),
      }),
  };
  late FoodSource _source = (widget.food ?? widget.draft)?.source ?? FoodSource.label;
  bool _applyToPastEntries = false;

  @override
  void dispose() {
    _name.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final values = {
      for (final MapEntry(key: n, value: c) in _values.entries)
        if (c.text.trim().isNotEmpty) n: parseNumber(c.text)!,
    };
    final old = widget.food;
    if (old != null) {
      await widget.app.foodLog
          .editFood(old.id, _name.text.trim(), _source, values, applyToPastEntries: _applyToPastEntries);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final food = await widget.app.nutrition.addFood(_name.text.trim(), _source, values);
    if (mounted) Navigator.of(context).pop(food);
  }

  Widget _field(Nutrient n) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextFormField(
          controller: _values[n],
          decoration: InputDecoration(labelText: '${n.label} (${n.unit})', hintText: 'N/A'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (s) {
            if ((s ?? '').trim().isEmpty) return null;
            final v = parseNumber(s);
            return v == null || v < 0 ? 'Enter a number of 0 or more, or leave empty for N/A' : null;
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.food == null ? 'New Food' : 'Edit Food')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (s) => (s ?? '').trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 16),
            SegmentedButton<FoodSource>(
              segments: const [
                ButtonSegment(value: FoodSource.label, label: Text('From a label')),
                ButtonSegment(value: FoodSource.estimate, label: Text('My estimate')),
              ],
              selected: {_source},
              onSelectionChanged: (s) => setState(() => _source = s.first),
            ),
            const SizedBox(height: 16),
            Text('Values per 100 g. Leave a field empty if you do not know it (N/A).',
                style: text.bodySmall),
            const SizedBox(height: 8),
            for (final n in Nutrient.values.where((n) => n.core)) _field(n),
            ExpansionTile(
              title: const Text('Optional nutrients'),
              tilePadding: EdgeInsets.zero,
              children: [for (final n in Nutrient.values.where((n) => !n.core)) _field(n)],
            ),
            if (widget.food != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Apply to past entries'),
                subtitle: const Text('Off: past Food Log Entries keep the values they had when you logged them.'),
                value: _applyToPastEntries,
                onChanged: (v) => setState(() => _applyToPastEntries = v),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
