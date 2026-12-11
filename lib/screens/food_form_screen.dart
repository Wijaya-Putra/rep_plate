import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'food_log_screen.dart';
import 'label_prompt_screen.dart';
import 'meal_prompt_screen.dart';
import 'ui.dart';

/// Lists the user's Foods; tap one to log it, or create a new one.
class FoodPickerScreen extends StatelessWidget {
  const FoodPickerScreen({super.key, required this.app});

  final AppLayer app;

  void _log(BuildContext context, Food food) =>
      pushScreen<void>(context, EntryScreen(app: app, foodName: food.name, food: food));

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Choose a Food',
      actions: [
        AppIconButton(
          icon: LucideIcons.camera,
          tooltip: 'Meal photo AI Prompt',
          onPressed: () => pushScreen<void>(context, MealPromptScreen(app: app)),
        ),
        AppIconButton(
          icon: LucideIcons.scanText,
          tooltip: 'Add from label photo',
          onPressed: () async {
            final food = await pushScreen<Food>(context, LabelPromptScreen(app: app));
            if (food != null && context.mounted) _log(context, food);
          },
        ),
      ],
      fab: ShadButton(
        leading: const Icon(LucideIcons.plus),
        onPressed: () async {
          final food = await pushScreen<Food>(context, FoodFormScreen(app: app));
          if (food != null && context.mounted) _log(context, food);
        },
        child: const Text('New Food'),
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder(
          future: Future.wait([app.foodLog.recentFoods(limit: 5), app.nutrition.foods()]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const AppLoading();
            final [recent, foods] = snapshot.data!;
            if (foods.isEmpty) return const Center(child: Text('No Foods yet. Create one.'));
            final text = ShadTheme.of(context).textTheme;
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

  Widget _header(String label, ShadTextTheme text) =>
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text(label, style: text.large));

  Widget _tile(BuildContext context, Food f) => AppTile(
        title: f.name,
        subtitle: f.per100g[Nutrient.energyKcal] == null
            ? 'N/A per 100 g'
            : '${formatAmount(f.per100g[Nutrient.energyKcal]!)} kcal per 100 g',
        trailing: AppIconButton(
          icon: LucideIcons.pencil,
          tooltip: 'Edit Food',
          onPressed: () => pushScreen<void>(context, FoodFormScreen(app: app, food: f)),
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
  final _form = GlobalKey<ShadFormState>();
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
        child: ShadInputFormField(
          controller: _values[n],
          label: Text('${n.label} (${n.unit})'),
          placeholder: const Text('N/A'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (s) {
            if (s.trim().isEmpty) return null;
            final v = parseNumber(s);
            return v == null || v < 0 ? 'Enter a number of 0 or more, or leave empty for N/A' : null;
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = ShadTheme.of(context).textTheme;
    return AppPage(
      title: widget.food == null ? 'New Food' : 'Edit Food',
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ShadInputFormField(
              controller: _name,
              label: const Text('Name'),
              validator: (s) => s.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 16),
            ShadTabs<FoodSource>(
              value: _source,
              onChanged: (s) => setState(() => _source = s),
              tabs: const [
                ShadTab(value: FoodSource.label, child: Text('From a label')),
                ShadTab(value: FoodSource.estimate, child: Text('My estimate')),
              ],
            ),
            const SizedBox(height: 16),
            Text('Values per 100 g. Leave a field empty if you do not know it (N/A).', style: text.muted),
            const SizedBox(height: 8),
            for (final n in Nutrient.values.where((n) => n.core)) _field(n),
            ShadAccordion<int>(children: [
              ShadAccordionItem(
                value: 0,
                title: const Text('Optional nutrients'),
                child: Column(children: [for (final n in Nutrient.values.where((n) => !n.core)) _field(n)]),
              ),
            ]),
            if (widget.food != null)
              ShadSwitchFormField(
                id: 'applyToPastEntries',
                initialValue: _applyToPastEntries,
                onChanged: (v) => setState(() => _applyToPastEntries = v),
                inputLabel: const Text('Apply to past entries'),
                inputSublabel: const Text('Off: past Food Log Entries keep the values they had when you logged them.'),
              ),
            const SizedBox(height: 16),
            ShadButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
