import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'ui.dart';

/// List, create, edit, delete and log Saved Meals.
class SavedMealsScreen extends StatelessWidget {
  const SavedMealsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _edit(BuildContext context, SavedMeal? meal) => pushScreen<void>(context, _SavedMealForm(app: app, meal: meal));

  Future<void> _log(BuildContext context, SavedMeal meal) async {
    final slots = await app.foodLog.mealSlots();
    if (!context.mounted) return;
    final slot = await pickOne<int>(context, 'Log ${meal.name} as', [for (final s in slots) (s.id, s.name)]);
    if (slot != null) await app.savedMeals.log(meal.id, at: DateTime.now(), slot: slot);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Saved Meals',
    fab: ShadIconButton(icon: const Icon(LucideIcons.plus), onPressed: () => _edit(context, null)),
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder(
        future: app.savedMeals.all(),
        builder: (context, snapshot) => ListView(
          children: [
            for (final m in snapshot.data ?? <SavedMeal>[])
              AppTile(
                title: m.name,
                subtitle: m.items.map((i) => '${i.food.name} ${i.grams.round()} g').join(', '),
                onTap: () => _edit(context, m),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  AppIconButton(icon: LucideIcons.listPlus, tooltip: 'Log', onPressed: () => _log(context, m)),
                  AppIconButton(
                      icon: LucideIcons.trash2, tooltip: 'Delete', onPressed: () => app.savedMeals.delete(m.id)),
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
    final food = await pickOne<Food>(context, 'Add Food', [for (final f in foods) (f, f.name)]);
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
  Widget build(BuildContext context) => AppPage(
    title: widget.meal == null ? 'Add Saved Meal' : 'Edit Saved Meal',
    actions: [AppIconButton(icon: LucideIcons.check, tooltip: 'Save', onPressed: _save)],
    body: ListView(padding: const EdgeInsets.all(16), children: [
      ShadInput(controller: name, placeholder: const Text('Name')),
      for (final (n, i) in items.indexed)
        Row(children: [
          Expanded(child: Text(i.food.name)),
          SizedBox(
              width: 100,
              child: ShadInput(
                  controller: i.grams,
                  keyboardType: TextInputType.number,
                  trailing: const Text('g'))),
          AppIconButton(icon: LucideIcons.x, tooltip: 'Remove', onPressed: () => setState(() => items.removeAt(n))),
        ]),
      ShadButton.ghost(
          onPressed: _addFood, leading: const Icon(LucideIcons.plus), child: const Text('Add Food')),
    ]),
  );
}
