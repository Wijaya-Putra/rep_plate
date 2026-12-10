import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_log_screen.dart';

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
      appBar: AppBar(title: const Text('Choose a Food')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Food'),
        onPressed: () async {
          final food = await Navigator.of(context)
              .push<Food>(MaterialPageRoute(builder: (_) => FoodFormScreen(app: app)));
          if (food != null && context.mounted) _log(context, food);
        },
      ),
      body: FutureBuilder(
        future: app.nutrition.foods(),
        builder: (context, snapshot) {
          final foods = snapshot.data;
          if (foods == null) return const Center(child: CircularProgressIndicator());
          if (foods.isEmpty) return const Center(child: Text('No Foods yet. Create one.'));
          return ListView(children: [
            for (final f in foods)
              ListTile(
                title: Text(f.name),
                subtitle: Text(f.per100g[Nutrient.energyKcal] == null
                    ? 'N/A per 100 g'
                    : '${formatAmount(f.per100g[Nutrient.energyKcal]!)} kcal per 100 g'),
                onTap: () => _log(context, f),
              ),
          ]);
        },
      ),
    );
  }
}

/// Creates a Food by hand. An empty nutrient field is N/A. Pops with the new Food.
class FoodFormScreen extends StatefulWidget {
  const FoodFormScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _values = {for (final n in Nutrient.values) n: TextEditingController()};
  FoodSource _source = FoodSource.label;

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
    final food = await widget.app.nutrition.addFood(_name.text.trim(), _source, {
      for (final MapEntry(key: n, value: c) in _values.entries)
        if (c.text.trim().isNotEmpty) n: parseNumber(c.text)!,
    });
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
      appBar: AppBar(title: const Text('New Food')),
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
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
