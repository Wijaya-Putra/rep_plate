import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';

/// List, create, edit, delete and log Saved Meals.
class SavedMealsScreen extends StatelessWidget {
  const SavedMealsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _edit(BuildContext context, SavedMeal? meal) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => _SavedMealForm(app: app, meal: meal)));

  Future<void> _log(BuildContext context, SavedMeal meal) async {
    final slots = await app.foodLog.mealSlots();
    if (!context.mounted) return;
    final slot = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Log ${meal.name} as'),
        children: [
          for (final s in slots)
            SimpleDialogOption(onPressed: () => Navigator.pop(context, s.id), child: Text(s.name)),
        ],
      ),
    );
    if (slot != null) await app.savedMeals.log(meal.id, at: DateTime.now(), slot: slot);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved Meals')),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Add Saved Meal',
      onPressed: () => _edit(context, null),
      child: const Icon(Icons.add),
    ),
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder(
        future: app.savedMeals.all(),
        builder: (context, snapshot) => ListView(
          children: [
            for (final m in snapshot.data ?? <SavedMeal>[])
              ListTile(
                title: Text(m.name),
                subtitle: Text(m.items.map((i) => '${i.food.name} ${i.grams.round()} g').join(', ')),
                onTap: () => _edit(context, m),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.playlist_add), tooltip: 'Log', onPressed: () => _log(context, m)),
                  IconButton(
                      icon: const Icon(Icons.delete), tooltip: 'Delete', onPressed: () => app.savedMeals.delete(m.id)),
                ]),
              ),
          ],
        ),
      ),
    ),
  );
}

class _SavedMealForm extends StatefulWidget {
  const _SavedMealForm({required this.app, this.meal});

  final AppLayer app;
  final SavedMeal? meal;

  @override
  State<_SavedMealForm> createState() => _SavedMealFormState();
}

class _SavedMealFormState extends State<_SavedMealForm> {
  late final name = TextEditingController(text: widget.meal?.name);
  late final items = [
    for (final i in widget.meal?.items ?? <SavedMealItem>[]) (food: i.food, grams: TextEditingController(text: '${i.grams}')),
  ];

  Future<void> _addFood() async {
    final foods = await widget.app.nutrition.foods();
    if (!mounted) return;
    final food = await showDialog<Food>(
      context: context,
      builder: (context) => SimpleDialog(title: const Text('Add Food'), children: [
        for (final f in foods) SimpleDialogOption(onPressed: () => Navigator.pop(context, f), child: Text(f.name)),
      ]),
    );
    if (food != null) setState(() => items.add((food: food, grams: TextEditingController())));
  }

  Future<void> _save() async {
    final list = [
      for (final i in items)
        if (double.tryParse(i.grams.text) case final g? when g > 0) (i.food.id, g),
    ];
    if (name.text.trim().isEmpty || list.isEmpty) return;
    final meal = widget.meal;
    if (meal == null) {
      await widget.app.savedMeals.create(name.text.trim(), list);
    } else {
      await widget.app.savedMeals.update(meal.id, name.text.trim(), list);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.meal == null ? 'Add Saved Meal' : 'Edit Saved Meal'), actions: [
      IconButton(icon: const Icon(Icons.check), tooltip: 'Save', onPressed: _save),
    ]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
      for (final (n, i) in items.indexed)
        Row(children: [
          Expanded(child: Text(i.food.name)),
          SizedBox(
              width: 100,
              child: TextField(
                  controller: i.grams,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(suffixText: 'g'))),
          IconButton(
              icon: const Icon(Icons.close), tooltip: 'Remove', onPressed: () => setState(() => items.removeAt(n))),
        ]),
      TextButton.icon(onPressed: _addFood, icon: const Icon(Icons.add), label: const Text('Add Food')),
    ]),
  );
}
