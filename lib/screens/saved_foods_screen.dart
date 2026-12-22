import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_form_screen.dart';
import 'ui.dart';

/// Opens the form for a new Food, or to edit [food].
Future<void> openFoodForm(BuildContext context, AppLayer app, [Food? food]) =>
    pushScreen<void>(context, FoodFormScreen(app: app, food: food, save: 'Save food'));

/// The user's Foods: search, add, edit and delete. Delete is on the edit form.
class SavedFoodsScreen extends StatefulWidget {
  const SavedFoodsScreen({super.key, required this.app, this.embedded = false});

  final AppLayer app;

  /// True: only the list, for a tab of [FoodsScreen].
  final bool embedded;

  @override
  State<SavedFoodsScreen> createState() => _SavedFoodsScreenState();
}

class _SavedFoodsScreenState extends State<SavedFoodsScreen> {
  String _query = '';

  void _open([Food? food]) => openFoodForm(context, widget.app, food);

  String _line(Food f) {
    final kcal = f.per100g[Nutrient.energyKcal];
    return kcal == null ? 'N/A' : '${formatAmount(kcal)} kcal per 100 g';
  }

  @override
  Widget build(BuildContext context) {
    final list = _list();
    if (widget.embedded) return list;
    return AppPage(
      title: 'Saved Foods',
      actions: [AppIconButton(icon: LucideIcons.plus, tooltip: 'New food', onPressed: _open)],
      body: list,
    );
  }

  Widget _list() => LiveQuery(
          listenable: widget.app,
          load: widget.app.nutrition.foods,
          builder: (context, snapshot) {
            final foods = snapshot.data;
            if (foods == null) return const AppLoading();
            final found = foods.where((f) => f.name.toLowerCase().contains(_query.trim().toLowerCase())).toList();
            return ListView(padding: const EdgeInsets.all(16), children: [
              ShadInput(
                leading: const Icon(LucideIcons.search, size: 20, color: AppColors.inkFaint),
                placeholder: const Text('Search foods'),
                onChanged: (q) => setState(() => _query = q),
              ),
              const SizedBox(height: 12),
              if (found.isEmpty)
                Text(foods.isEmpty ? 'No foods yet. Tap + to add one.' : 'No food has that name.',
                    style: AppText.bodySmall)
              else
                AppGroup(children: [
                  for (final f in found) AppTile(title: f.name, subtitle: _line(f), onTap: () => _open(f)),
                ]),
            ]);
          },
        );
}
