import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// List, create, edit, delete and log Saved Meals.
class SavedMealsScreen extends StatelessWidget {
  const SavedMealsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _edit(BuildContext context, SavedMeal? meal) => pushScreen<void>(context, _SavedMealForm(app: app, meal: meal));

  /// Logs the whole meal now, into the Meal Slot that fits the time of day.
  Future<void> _log(BuildContext context, SavedMeal meal) async {
    final slots = await app.foodLog.mealSlots();
    final now = DateTime.now();
    final slot = slots.firstWhere((s) => s.id == defaultSlotFor(now, slots));
    await app.savedMeals.log(meal.id, at: now, slot: slot.id);
    if (context.mounted) showToast(context, 'Logged ${meal.name} to ${slot.name}');
  }

  Future<void> _options(BuildContext context, SavedMeal meal) => showAppSheet<void>(
        context,
        (sheet) => AppGroup(children: [
          AppTile(
              title: 'Edit',
              icon: LucideIcons.pencil,
              onTap: () {
                Navigator.pop(sheet);
                _edit(context, meal);
              }),
          AppTile(
              title: 'Delete',
              icon: LucideIcons.trash2,
              destructive: true,
              onTap: () async {
                Navigator.pop(sheet);
                final ok = await confirmDialog(context,
                    title: 'Delete ${meal.name}?',
                    body: 'Entries already logged stay.',
                    confirm: 'Delete',
                    destructive: true);
                if (ok) await app.savedMeals.delete(meal.id);
              }),
        ]),
      );

  String _kcal(SavedMeal m) {
    final known = m.items.where((i) => i.food.per100g[Nutrient.energyKcal] != null);
    if (known.isEmpty) return 'N/A';
    return '${formatAmount(known.fold(0.0, (t, i) => t + i.food.per100g[Nutrient.energyKcal]! * i.grams / 100))} kcal';
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Saved Meals',
    actions: [AppIconButton(icon: LucideIcons.plus, tooltip: 'New Saved Meal', onPressed: () => _edit(context, null))],
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder(
        future: app.savedMeals.all(),
        builder: (context, snapshot) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final m in snapshot.data ?? <SavedMeal>[])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
                  child: Row(children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _edit(context, m),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m.name, style: AppText.cardTitle.copyWith(fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(m.items.map((i) => i.food.name).join(', '), style: AppText.bodySmall),
                          const SizedBox(height: 6),
                          Text(_kcal(m), style: AppText.cardTitle.copyWith(fontSize: 14)),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppButton('Log', kind: AppButtonKind.tint, small: true, expand: false, onPressed: () => _log(context, m)),
                    AppIconButton(icon: LucideIcons.ellipsis, tooltip: '${m.name} options', onPressed: () => _options(context, m)),
                  ]),
                ),
              ),
            const Text('Tap Log to add a whole meal to today in one step.',
                style: TextStyle(fontSize: 13, height: 18 / 13, color: AppColors.inkMuted)),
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
