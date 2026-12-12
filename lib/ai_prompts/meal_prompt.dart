import 'dart:convert';

import '../food_log/food_log.dart';
import '../nutrition/nutrition.dart';

export '../nutrition/nutrients.dart' show Nutrient, Nutrients;

/// One food the AI saw in a meal photo.
class MealItem {
  const MealItem(this.name, this.grams, this.per100g, {this.foodId});

  /// Set for a Food that the user already has; saving then makes no new Food.
  final int? foodId;
  final String name;
  final double grams;
  final Nutrients per100g;
}

/// Parsed AI reply: [items] when valid, else field-level [errors]. Never both.
typedef MealParse = ({List<MealItem> items, List<String> errors});

/// The meal-photo AI Prompt (schema `repplate.meal.v1`) and its reply parser.
class MealPrompt {
  MealPrompt(this._nutrition, this._foodLog);

  final Nutrition _nutrition;
  final FoodLog _foodLog;

  static const schema = 'repplate.meal.v1';

  String get text => '''
Look at the photo of my meal. List each food you see and estimate its weight in grams.
Use the local Indonesian name for each food (for example "nasi goreng", "tempe goreng").
Give nutrition per 100 g of each food. Use null for a value you cannot estimate.
Reply with JSON only, with no other text, in this exact format:
{"schema":"$schema","items":[{"name":"nasi goreng","grams":250,"per_100g":{${[
    for (final n in Nutrient.values.where((n) => n.core)) '"${n.column}":0'
  ].join(',')}}}]}
Optional keys in per_100g (leave out when unknown): ${[
    for (final n in Nutrient.values.where((n) => !n.core)) n.column
  ].join(', ')}.
Do not add any other keys.''';

  MealParse parse(String reply) {
    final errors = <String>[];
    Object? json;
    try {
      json = jsonDecode(reply.trim());
    } on FormatException catch (e) {
      return (items: const [], errors: ['Reply is not valid JSON: ${e.message}']);
    }
    if (json is! Map) return (items: const [], errors: ['Reply must be a JSON object']);
    if (json['schema'] != schema) errors.add('schema must be "$schema"');
    for (final k in json.keys) {
      if (k != 'schema' && k != 'items') errors.add('Unknown key: $k');
    }
    final raw = json['items'];
    final items = <MealItem>[];
    if (raw is! List || raw.isEmpty) {
      errors.add('items must be a non-empty list');
    } else {
      for (final (i, it) in raw.indexed) {
        final item = _item(it, 'items[$i]', errors);
        if (item != null) items.add(item);
      }
    }
    return errors.isEmpty ? (items: items, errors: const []) : (items: const [], errors: errors);
  }

  MealItem? _item(Object? it, String path, List<String> errors) {
    if (it is! Map) {
      errors.add('$path must be an object');
      return null;
    }
    final before = errors.length;
    for (final k in it.keys) {
      if (k != 'name' && k != 'grams' && k != 'per_100g') errors.add('$path.$k is not a known key');
    }
    final name = it['name'];
    if (name is! String || name.trim().isEmpty) errors.add('$path.name must be text');
    final grams = it['grams'];
    if (grams is! num || grams < 0) errors.add('$path.grams must be a number of 0 or more');
    final per = it['per_100g'];
    final values = <Nutrient, double>{};
    if (per is! Map) {
      errors.add('$path.per_100g must be an object');
    } else {
      final byColumn = {for (final n in Nutrient.values) n.column: n};
      for (final k in per.keys) {
        if (!byColumn.containsKey(k)) errors.add('$path.per_100g.$k is not a known nutrient');
      }
      for (final n in Nutrient.values) {
        final key = '$path.per_100g.${n.column}';
        if (!per.containsKey(n.column)) {
          if (n.core) errors.add('$key is missing (use null if unknown)');
          continue;
        }
        final v = per[n.column];
        if (v == null) continue;
        if (v is! num || v < 0) {
          errors.add('$key must be a number of 0 or more, or null');
        } else {
          values[n] = v.toDouble();
        }
      }
    }
    if (errors.length > before) return null;
    return MealItem((name as String).trim(), (grams as num).toDouble(), values);
  }

  /// Saves each item as a Low-accuracy Food Log Entry, with a new Food unless it has one.
  Future<void> save(List<MealItem> items, {required DateTime at, required int slot}) async {
    // No outer transaction: the listeners of addFood would query inside it after it closes.
    final rows = <(Food, double)>[];
    for (final i in items) {
      // The mealPhoto source on the entry makes it Low accuracy, also for a Food that the user has.
      final food = i.foodId == null
          ? await _nutrition.addFood(i.name, FoodSource.mealPhoto, i.per100g)
          : Food(i.foodId!, i.name, FoodSource.mealPhoto, i.per100g);
      rows.add((food, i.grams));
    }
    await _foodLog.logAll(rows, at: at, slot: slot);
  }
}
