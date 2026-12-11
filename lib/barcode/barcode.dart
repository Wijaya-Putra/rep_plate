import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../database.dart';
import '../nutrition/nutrition.dart';

/// A product that Open Food Facts knows, with values per 100 g.
typedef OffProduct = ({String name, Nutrients per100g});

/// The seam to Open Food Facts. Tests use a fake.
abstract class OffClient {
  /// The product, or null when Open Food Facts does not know the barcode.
  Future<OffProduct?> lookup(String barcode);
}

/// Never finds anything. Used when no client is given.
class NoOffClient implements OffClient {
  const NoOffClient();
  @override
  Future<OffProduct?> lookup(String barcode) async => null;
}

/// Real client for the Open Food Facts API (no key). Data is ODbL: credit it in About.
class HttpOffClient implements OffClient {
  @override
  Future<OffProduct?> lookup(String barcode) async {
    final client = HttpClient()..userAgent = 'RepPlate/0.1 (personal app)';
    try {
      final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$barcode.json',
          {'fields': 'product_name,nutriments'});
      final res = await (await client.getUrl(uri)).close();
      if (res.statusCode == 404) return null;
      if (res.statusCode != 200) throw HttpException('Open Food Facts status ${res.statusCode}');
      final json = jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
      if (json['status'] != 1) return null;
      final product = json['product'] as Map<String, dynamic>;
      final name = (product['product_name'] as String?)?.trim() ?? '';
      final n = product['nutriments'] as Map<String, dynamic>? ?? {};
      double? v(String k, [double scale = 1]) => n[k] is num ? (n[k] as num).toDouble() * scale : null;
      // OFF gives salt/sodium/minerals in g per 100 g; the app stores mg.
      final values = <Nutrient, double?>{
        Nutrient.energyKcal: v('energy-kcal_100g'),
        Nutrient.proteinG: v('proteins_100g'),
        Nutrient.carbohydrateG: v('carbohydrates_100g'),
        Nutrient.sugarG: v('sugars_100g'),
        Nutrient.fiberG: v('fiber_100g'),
        Nutrient.fatG: v('fat_100g'),
        Nutrient.saturatedFatG: v('saturated-fat_100g'),
        Nutrient.sodiumMg: v('sodium_100g', 1000),
      };
      if (name.isEmpty) return null;
      return (name: name, per100g: {for (final e in values.entries) if (e.value != null) e.key: e.value!});
    } finally {
      client.close();
    }
  }
}

/// Open Food Facts could not be reached or failed. This is not the same as "not found".
class LookupFailed implements Exception {
  const LookupFailed();
}

/// Barcode scan: own Foods first, then Open Food Facts.
class Barcodes {
  Barcodes(this._db, this._nutrition, this._off);

  final AppDatabase _db;
  final Nutrition _nutrition;
  final OffClient _off;

  /// The Food for [barcode], or null when it is unknown (offer the label-photo AI Prompt or manual entry).
  /// Throws [LookupFailed] when Open Food Facts cannot be reached; the user can still add the product by hand.
  /// An Open Food Facts hit is saved with its barcode, so the next scan works offline.
  Future<Food?> scan(String barcode) async {
    final row = await (_db.select(_db.foods)..where((f) => f.barcode.equals(barcode))..limit(1)).getSingleOrNull();
    if (row != null) return Food(row.id, row.name, row.source, nutrientsOf(row));
    final OffProduct? product;
    try {
      product = await _off.lookup(barcode);
    } catch (_) {
      throw const LookupFailed();
    }
    if (product == null) return null;
    final food = await _nutrition.addFood(product.name, FoodSource.barcode, product.per100g);
    await attach(food, barcode);
    return food;
  }

  /// Saves [barcode] on a Food that the user added by label photo or by hand.
  Future<void> attach(Food food, String barcode) =>
      (_db.update(_db.foods)..where((f) => f.id.equals(food.id))).write(FoodsCompanion(barcode: Value(barcode)));
}
