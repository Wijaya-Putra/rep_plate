import 'package:drift/drift.dart';

/// One row only (id 1): targets the user set by hand. Null means "use the default".
@DataClassName('TargetOverrideRow')
class TargetOverrides extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get kcal => integer().nullable()();
  IntColumn get proteinG => integer().nullable()();
  IntColumn get fatG => integer().nullable()();
  IntColumn get carbsG => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
