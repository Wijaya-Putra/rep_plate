import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'saved_foods_screen.dart';
import 'saved_meals_screen.dart';
import 'ui.dart';

/// The one Foods entry: a Saved Foods tab and a Saved Meals tab.
class FoodsScreen extends StatefulWidget {
  const FoodsScreen({super.key, required this.app, this.meals = false});

  final AppLayer app;

  /// True: open on the Saved Meals tab.
  final bool meals;

  @override
  State<FoodsScreen> createState() => _FoodsScreenState();
}

class _FoodsScreenState extends State<FoodsScreen> {
  late bool _meals = widget.meals;

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Foods',
        actions: [
          AppIconButton(
              icon: LucideIcons.plus,
              tooltip: _meals ? 'New Saved Meal' : 'New food',
              onPressed: () =>
                  _meals ? openSavedMealForm(context, widget.app, null) : openFoodForm(context, widget.app)),
        ],
        body: Column(children: [
          AppUnderlineTabs<bool>(
            value: _meals,
            options: const [(false, 'Saved Foods'), (true, 'Saved Meals')],
            onChanged: (v) => setState(() => _meals = v),
          ),
          Expanded(
              child: _meals
                  ? SavedMealsScreen(app: widget.app, embedded: true)
                  : SavedFoodsScreen(app: widget.app, embedded: true)),
        ]),
      );
}
