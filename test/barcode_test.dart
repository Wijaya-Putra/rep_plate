import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeOff implements OffClient {
  FakeOff(this.products);
  final Map<String, OffProduct> products;
  bool offline = false;
  int calls = 0;

  @override
  Future<OffProduct?> lookup(String barcode) async {
    calls++;
    if (offline) throw Exception('no network');
    return products[barcode];
  }
}

void main() {
  late AppLayer app;
  late FakeOff off;
  setUp(() {
    off = FakeOff({'8990': (name: 'Wafer', per100g: {Nutrient.energyKcal: 500.0, Nutrient.proteinG: 6.0})});
    app = AppLayer(AppDatabase(NativeDatabase.memory()), off: off);
  });
  tearDown(() => app.close());

  test('an Open Food Facts hit is saved as a barcode Food with High accuracy', () async {
    final food = (await app.barcodes.scan('8990'))!;
    expect(food.name, 'Wafer');
    expect(food.source, FoodSource.barcode);
    expect(food.per100g[Nutrient.energyKcal], 500);
    expect(food.per100g.containsKey(Nutrient.sugarG), isFalse);
    expect(accuracyOf(food.source, weighed: true).level, AccuracyLevel.high);
  });

  test('a second scan of a saved barcode works offline', () async {
    final first = (await app.barcodes.scan('8990'))!;
    off.offline = true;
    final callsBefore = off.calls;
    final second = (await app.barcodes.scan('8990'))!;
    expect(second.id, first.id);
    expect(off.calls, callsBefore);
    expect((await app.nutrition.foods()).length, 1);
  });

  test('a barcode that nobody knows returns null', () async {
    expect(await app.barcodes.scan('0000'), isNull);
  });

  test('a network failure is not "not found"', () async {
    off.offline = true;
    expect(app.barcodes.scan('0000'), throwsA(isA<LookupFailed>()));
  });

  test('a manual or label Food gets its barcode, and the next scan finds it', () async {
    final food = await app.nutrition.addFood('Biskuit', FoodSource.label, {Nutrient.energyKcal: 480.0});
    await app.barcodes.attach(food, '1234');
    off.offline = true;
    expect((await app.barcodes.scan('1234'))!.id, food.id);
    expect(off.calls, 0);
  });

  test('a local Food wins over Open Food Facts', () async {
    final food = await app.nutrition.addFood('Mine', FoodSource.estimate, {Nutrient.energyKcal: 1.0});
    await app.barcodes.attach(food, '8990');
    expect((await app.barcodes.scan('8990'))!.name, 'Mine');
    expect(off.calls, 0);
  });
}
