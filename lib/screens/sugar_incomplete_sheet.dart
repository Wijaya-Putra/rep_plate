import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_form_screen.dart';
import 'food_log_screen.dart';
import 'quick_add_screen.dart';
import 'sheets.dart';
import 'ui.dart';

/// "Sugar incomplete": the Foods and Quick Adds of [day] with no sugar value, each with an Add sugar link.
Future<void> showSugarIncomplete(BuildContext context, AppLayer app, DateTime day, {DateTime? now}) async {
  final sugar = await app.foodLog.sugarOn(day);
  final slots = await app.foodLog.mealSlots();
  if (!context.mounted || !sugar.incomplete) return;
  await showAppSheet<void>(context, (_) => _SugarIncomplete(app: app, day: day, now: now, slots: slots, initial: sugar));
}

class _SugarIncomplete extends StatefulWidget {
  const _SugarIncomplete(
      {required this.app, required this.day, required this.now, required this.slots, required this.initial});

  final AppLayer app;
  final DateTime day;
  final DateTime? now;
  final List<MealSlot> slots;
  final SugarTotal initial;

  @override
  State<_SugarIncomplete> createState() => _SugarIncompleteState();
}

class _SugarIncompleteState extends State<_SugarIncomplete> {
  late SugarTotal _sugar = widget.initial;

  AppLayer get app => widget.app;

  /// Opens the form of [e], then shows what is still missing. The sheet closes when nothing is.
  Future<void> _add(FoodLogEntry e) async {
    if (e.isQuickAdd) {
      await pushScreen<void>(context, QuickAddScreen(app: app, entry: e, now: widget.now, addSugar: true));
    } else {
      final food = (await app.nutrition.foods()).where((f) => f.id == e.foodId).firstOrNull;
      if (!mounted) return;
      if (food == null) {
        await _addToDeleted(e);
      } else {
        await pushScreen<void>(context, FoodFormScreen(app: app, food: food, addingSugar: true));
      }
    }
    final sugar = await app.foodLog.sugarOn(widget.day);
    if (!mounted) return;
    if (!sugar.incomplete) return Navigator.of(context).pop();
    setState(() => _sugar = sugar);
  }

  /// A deleted Food has no form, so the value goes to its logged entries of every day.
  Future<void> _addToDeleted(FoodLogEntry e) async {
    final text = await showInputSheet(context,
        title: 'Sugar in ${e.foodName}',
        label: 'Grams per 100 g. This Food was deleted, so its logged entries with this name get it.',
        keyboardType: decimalKeyboard,
        validator: (s) => (parseNumber(s) ?? -1) < 0 ? 'Enter a number of 0 or more' : null);
    if (text != null) await app.foodLog.addSugarToEntries(e, parseNumber(text)!);
  }

  /// "These Foods and Quick Adds have no sugar value. They count as 0 g in your total."
  String get _text {
    final foods = _sugar.foods.length, quick = _sugar.quickAdds;
    if (foods + quick == 1) {
      return 'This ${foods == 1 ? 'Food' : 'Quick Add'} has no sugar value. It counts as 0 g in your total.';
    }
    final what = [if (foods > 0) 'Foods', if (quick > 0) 'Quick Adds'].join(' and ');
    return 'These $what have no sugar value. They count as 0 g in your total.';
  }

  Widget _row(FoodLogEntry e, {required bool first}) {
    final slot = widget.slots.where((s) => s.id == e.slotId).firstOrNull?.name;
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: AppColors.divider))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.foodName, style: AppText.body.copyWith(fontSize: 16)),
            const SizedBox(height: 2),
            Text([?slot, sourceName(e.source)].join(' · '), style: AppText.bodySmall),
          ]),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Add sugar to ${e.foodName}',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _add(e),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text('Add sugar', style: AppText.cardTitle.copyWith(color: AppColors.primary))),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Sugar incomplete', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(_text, style: AppText.bodySmall.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        for (final (i, e) in [..._sugar.foods, ..._sugar.quickAddEntries].indexed) _row(e, first: i == 0),
        const SizedBox(height: 12),
        AppButton('Close', onPressed: () => Navigator.of(context).pop()),
      ]);
}
