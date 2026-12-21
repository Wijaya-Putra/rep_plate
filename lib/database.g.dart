// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Sex, int> sex =
      GeneratedColumn<int>(
        'sex',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Sex>($ProfilesTable.$convertersex);
  static const VerificationMeta _ageYearsMeta = const VerificationMeta(
    'ageYears',
  );
  @override
  late final GeneratedColumn<int> ageYears = GeneratedColumn<int>(
    'age_years',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityLevel, int> activity =
      GeneratedColumn<int>(
        'activity',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<ActivityLevel>($ProfilesTable.$converteractivity);
  @override
  late final GeneratedColumnWithTypeConverter<Goal, int> goal =
      GeneratedColumn<int>(
        'goal',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Goal>($ProfilesTable.$convertergoal);
  static const VerificationMeta _rateKgPerWeekMeta = const VerificationMeta(
    'rateKgPerWeek',
  );
  @override
  late final GeneratedColumn<double> rateKgPerWeek = GeneratedColumn<double>(
    'rate_kg_per_week',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoBase64Meta = const VerificationMeta(
    'photoBase64',
  );
  @override
  late final GeneratedColumn<String> photoBase64 = GeneratedColumn<String>(
    'photo_base64',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalWeightKgMeta = const VerificationMeta(
    'goalWeightKg',
  );
  @override
  late final GeneratedColumn<double> goalWeightKg = GeneratedColumn<double>(
    'goal_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sex,
    ageYears,
    heightCm,
    weightKg,
    activity,
    goal,
    rateKgPerWeek,
    name,
    photoBase64,
    goalWeightKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('age_years')) {
      context.handle(
        _ageYearsMeta,
        ageYears.isAcceptableOrUnknown(data['age_years']!, _ageYearsMeta),
      );
    } else if (isInserting) {
      context.missing(_ageYearsMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('rate_kg_per_week')) {
      context.handle(
        _rateKgPerWeekMeta,
        rateKgPerWeek.isAcceptableOrUnknown(
          data['rate_kg_per_week']!,
          _rateKgPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rateKgPerWeekMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('photo_base64')) {
      context.handle(
        _photoBase64Meta,
        photoBase64.isAcceptableOrUnknown(
          data['photo_base64']!,
          _photoBase64Meta,
        ),
      );
    }
    if (data.containsKey('goal_weight_kg')) {
      context.handle(
        _goalWeightKgMeta,
        goalWeightKg.isAcceptableOrUnknown(
          data['goal_weight_kg']!,
          _goalWeightKgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sex: $ProfilesTable.$convertersex.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sex'],
        )!,
      ),
      ageYears: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_years'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      activity: $ProfilesTable.$converteractivity.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}activity'],
        )!,
      ),
      goal: $ProfilesTable.$convertergoal.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}goal'],
        )!,
      ),
      rateKgPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_kg_per_week'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      photoBase64: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_base64'],
      ),
      goalWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_weight_kg'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Sex, int, int> $convertersex =
      const EnumIndexConverter<Sex>(Sex.values);
  static JsonTypeConverter2<ActivityLevel, int, int> $converteractivity =
      const EnumIndexConverter<ActivityLevel>(ActivityLevel.values);
  static JsonTypeConverter2<Goal, int, int> $convertergoal =
      const EnumIndexConverter<Goal>(Goal.values);
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final Sex sex;
  final int ageYears;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final Goal goal;
  final double rateKgPerWeek;
  final String? name;

  /// Small JPEG as base64 text, so that the JSON backup includes it.
  final String? photoBase64;
  final double? goalWeightKg;
  const ProfileRow({
    required this.id,
    required this.sex,
    required this.ageYears,
    required this.heightCm,
    required this.weightKg,
    required this.activity,
    required this.goal,
    required this.rateKgPerWeek,
    this.name,
    this.photoBase64,
    this.goalWeightKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['sex'] = Variable<int>($ProfilesTable.$convertersex.toSql(sex));
    }
    map['age_years'] = Variable<int>(ageYears);
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    {
      map['activity'] = Variable<int>(
        $ProfilesTable.$converteractivity.toSql(activity),
      );
    }
    {
      map['goal'] = Variable<int>($ProfilesTable.$convertergoal.toSql(goal));
    }
    map['rate_kg_per_week'] = Variable<double>(rateKgPerWeek);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || photoBase64 != null) {
      map['photo_base64'] = Variable<String>(photoBase64);
    }
    if (!nullToAbsent || goalWeightKg != null) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      sex: Value(sex),
      ageYears: Value(ageYears),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      activity: Value(activity),
      goal: Value(goal),
      rateKgPerWeek: Value(rateKgPerWeek),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      photoBase64: photoBase64 == null && nullToAbsent
          ? const Value.absent()
          : Value(photoBase64),
      goalWeightKg: goalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(goalWeightKg),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      sex: $ProfilesTable.$convertersex.fromJson(
        serializer.fromJson<int>(json['sex']),
      ),
      ageYears: serializer.fromJson<int>(json['ageYears']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      activity: $ProfilesTable.$converteractivity.fromJson(
        serializer.fromJson<int>(json['activity']),
      ),
      goal: $ProfilesTable.$convertergoal.fromJson(
        serializer.fromJson<int>(json['goal']),
      ),
      rateKgPerWeek: serializer.fromJson<double>(json['rateKgPerWeek']),
      name: serializer.fromJson<String?>(json['name']),
      photoBase64: serializer.fromJson<String?>(json['photoBase64']),
      goalWeightKg: serializer.fromJson<double?>(json['goalWeightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sex': serializer.toJson<int>($ProfilesTable.$convertersex.toJson(sex)),
      'ageYears': serializer.toJson<int>(ageYears),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'activity': serializer.toJson<int>(
        $ProfilesTable.$converteractivity.toJson(activity),
      ),
      'goal': serializer.toJson<int>(
        $ProfilesTable.$convertergoal.toJson(goal),
      ),
      'rateKgPerWeek': serializer.toJson<double>(rateKgPerWeek),
      'name': serializer.toJson<String?>(name),
      'photoBase64': serializer.toJson<String?>(photoBase64),
      'goalWeightKg': serializer.toJson<double?>(goalWeightKg),
    };
  }

  ProfileRow copyWith({
    int? id,
    Sex? sex,
    int? ageYears,
    double? heightCm,
    double? weightKg,
    ActivityLevel? activity,
    Goal? goal,
    double? rateKgPerWeek,
    Value<String?> name = const Value.absent(),
    Value<String?> photoBase64 = const Value.absent(),
    Value<double?> goalWeightKg = const Value.absent(),
  }) => ProfileRow(
    id: id ?? this.id,
    sex: sex ?? this.sex,
    ageYears: ageYears ?? this.ageYears,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activity: activity ?? this.activity,
    goal: goal ?? this.goal,
    rateKgPerWeek: rateKgPerWeek ?? this.rateKgPerWeek,
    name: name.present ? name.value : this.name,
    photoBase64: photoBase64.present ? photoBase64.value : this.photoBase64,
    goalWeightKg: goalWeightKg.present ? goalWeightKg.value : this.goalWeightKg,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      sex: data.sex.present ? data.sex.value : this.sex,
      ageYears: data.ageYears.present ? data.ageYears.value : this.ageYears,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      activity: data.activity.present ? data.activity.value : this.activity,
      goal: data.goal.present ? data.goal.value : this.goal,
      rateKgPerWeek: data.rateKgPerWeek.present
          ? data.rateKgPerWeek.value
          : this.rateKgPerWeek,
      name: data.name.present ? data.name.value : this.name,
      photoBase64: data.photoBase64.present
          ? data.photoBase64.value
          : this.photoBase64,
      goalWeightKg: data.goalWeightKg.present
          ? data.goalWeightKg.value
          : this.goalWeightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('sex: $sex, ')
          ..write('ageYears: $ageYears, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('activity: $activity, ')
          ..write('goal: $goal, ')
          ..write('rateKgPerWeek: $rateKgPerWeek, ')
          ..write('name: $name, ')
          ..write('photoBase64: $photoBase64, ')
          ..write('goalWeightKg: $goalWeightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sex,
    ageYears,
    heightCm,
    weightKg,
    activity,
    goal,
    rateKgPerWeek,
    name,
    photoBase64,
    goalWeightKg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.sex == this.sex &&
          other.ageYears == this.ageYears &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.activity == this.activity &&
          other.goal == this.goal &&
          other.rateKgPerWeek == this.rateKgPerWeek &&
          other.name == this.name &&
          other.photoBase64 == this.photoBase64 &&
          other.goalWeightKg == this.goalWeightKg);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<Sex> sex;
  final Value<int> ageYears;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<ActivityLevel> activity;
  final Value<Goal> goal;
  final Value<double> rateKgPerWeek;
  final Value<String?> name;
  final Value<String?> photoBase64;
  final Value<double?> goalWeightKg;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.sex = const Value.absent(),
    this.ageYears = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.activity = const Value.absent(),
    this.goal = const Value.absent(),
    this.rateKgPerWeek = const Value.absent(),
    this.name = const Value.absent(),
    this.photoBase64 = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required Sex sex,
    required int ageYears,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activity,
    required Goal goal,
    required double rateKgPerWeek,
    this.name = const Value.absent(),
    this.photoBase64 = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
  }) : sex = Value(sex),
       ageYears = Value(ageYears),
       heightCm = Value(heightCm),
       weightKg = Value(weightKg),
       activity = Value(activity),
       goal = Value(goal),
       rateKgPerWeek = Value(rateKgPerWeek);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<int>? sex,
    Expression<int>? ageYears,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<int>? activity,
    Expression<int>? goal,
    Expression<double>? rateKgPerWeek,
    Expression<String>? name,
    Expression<String>? photoBase64,
    Expression<double>? goalWeightKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sex != null) 'sex': sex,
      if (ageYears != null) 'age_years': ageYears,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (activity != null) 'activity': activity,
      if (goal != null) 'goal': goal,
      if (rateKgPerWeek != null) 'rate_kg_per_week': rateKgPerWeek,
      if (name != null) 'name': name,
      if (photoBase64 != null) 'photo_base64': photoBase64,
      if (goalWeightKg != null) 'goal_weight_kg': goalWeightKg,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<Sex>? sex,
    Value<int>? ageYears,
    Value<double>? heightCm,
    Value<double>? weightKg,
    Value<ActivityLevel>? activity,
    Value<Goal>? goal,
    Value<double>? rateKgPerWeek,
    Value<String?>? name,
    Value<String?>? photoBase64,
    Value<double?>? goalWeightKg,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      sex: sex ?? this.sex,
      ageYears: ageYears ?? this.ageYears,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activity: activity ?? this.activity,
      goal: goal ?? this.goal,
      rateKgPerWeek: rateKgPerWeek ?? this.rateKgPerWeek,
      name: name ?? this.name,
      photoBase64: photoBase64 ?? this.photoBase64,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sex.present) {
      map['sex'] = Variable<int>($ProfilesTable.$convertersex.toSql(sex.value));
    }
    if (ageYears.present) {
      map['age_years'] = Variable<int>(ageYears.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (activity.present) {
      map['activity'] = Variable<int>(
        $ProfilesTable.$converteractivity.toSql(activity.value),
      );
    }
    if (goal.present) {
      map['goal'] = Variable<int>(
        $ProfilesTable.$convertergoal.toSql(goal.value),
      );
    }
    if (rateKgPerWeek.present) {
      map['rate_kg_per_week'] = Variable<double>(rateKgPerWeek.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoBase64.present) {
      map['photo_base64'] = Variable<String>(photoBase64.value);
    }
    if (goalWeightKg.present) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('sex: $sex, ')
          ..write('ageYears: $ageYears, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('activity: $activity, ')
          ..write('goal: $goal, ')
          ..write('rateKgPerWeek: $rateKgPerWeek, ')
          ..write('name: $name, ')
          ..write('photoBase64: $photoBase64, ')
          ..write('goalWeightKg: $goalWeightKg')
          ..write(')'))
        .toString();
  }
}

class $WeightEntriesTable extends WeightEntries
    with TableInfo<$WeightEntriesTable, WeightEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kgMeta = const VerificationMeta('kg');
  @override
  late final GeneratedColumn<double> kg = GeneratedColumn<double>(
    'kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, kg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kg')) {
      context.handle(_kgMeta, kg.isAcceptableOrUnknown(data['kg']!, _kgMeta));
    } else if (isInserting) {
      context.missing(_kgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kg'],
      )!,
    );
  }

  @override
  $WeightEntriesTable createAlias(String alias) {
    return $WeightEntriesTable(attachedDatabase, alias);
  }
}

class WeightEntry extends DataClass implements Insertable<WeightEntry> {
  final int id;
  final DateTime date;
  final double kg;
  const WeightEntry({required this.id, required this.date, required this.kg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['kg'] = Variable<double>(kg);
    return map;
  }

  WeightEntriesCompanion toCompanion(bool nullToAbsent) {
    return WeightEntriesCompanion(
      id: Value(id),
      date: Value(date),
      kg: Value(kg),
    );
  }

  factory WeightEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightEntry(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      kg: serializer.fromJson<double>(json['kg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'kg': serializer.toJson<double>(kg),
    };
  }

  WeightEntry copyWith({int? id, DateTime? date, double? kg}) => WeightEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    kg: kg ?? this.kg,
  );
  WeightEntry copyWithCompanion(WeightEntriesCompanion data) {
    return WeightEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      kg: data.kg.present ? data.kg.value : this.kg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kg: $kg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, kg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.kg == this.kg);
}

class WeightEntriesCompanion extends UpdateCompanion<WeightEntry> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<double> kg;
  const WeightEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.kg = const Value.absent(),
  });
  WeightEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required double kg,
  }) : date = Value(date),
       kg = Value(kg);
  static Insertable<WeightEntry> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<double>? kg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (kg != null) 'kg': kg,
    });
  }

  WeightEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<double>? kg,
  }) {
    return WeightEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      kg: kg ?? this.kg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kg.present) {
      map['kg'] = Variable<double>(kg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kg: $kg')
          ..write(')'))
        .toString();
  }
}

class $FoodsTable extends Foods with TableInfo<$FoodsTable, FoodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _energyKcalMeta = const VerificationMeta(
    'energyKcal',
  );
  @override
  late final GeneratedColumn<double> energyKcal = GeneratedColumn<double>(
    'energy_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbohydrateGMeta = const VerificationMeta(
    'carbohydrateG',
  );
  @override
  late final GeneratedColumn<double> carbohydrateG = GeneratedColumn<double>(
    'carbohydrate_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarGMeta = const VerificationMeta('sugarG');
  @override
  late final GeneratedColumn<double> sugarG = GeneratedColumn<double>(
    'sugar_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saturatedFatGMeta = const VerificationMeta(
    'saturatedFatG',
  );
  @override
  late final GeneratedColumn<double> saturatedFatG = GeneratedColumn<double>(
    'saturated_fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMgMeta = const VerificationMeta(
    'cholesterolMg',
  );
  @override
  late final GeneratedColumn<double> cholesterolMg = GeneratedColumn<double>(
    'cholesterol_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phosphorusMgMeta = const VerificationMeta(
    'phosphorusMg',
  );
  @override
  late final GeneratedColumn<double> phosphorusMg = GeneratedColumn<double>(
    'phosphorus_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zincMgMeta = const VerificationMeta('zincMg');
  @override
  late final GeneratedColumn<double> zincMg = GeneratedColumn<double>(
    'zinc_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _copperMgMeta = const VerificationMeta(
    'copperMg',
  );
  @override
  late final GeneratedColumn<double> copperMg = GeneratedColumn<double>(
    'copper_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thiaminMgMeta = const VerificationMeta(
    'thiaminMg',
  );
  @override
  late final GeneratedColumn<double> thiaminMg = GeneratedColumn<double>(
    'thiamin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _riboflavinMgMeta = const VerificationMeta(
    'riboflavinMg',
  );
  @override
  late final GeneratedColumn<double> riboflavinMg = GeneratedColumn<double>(
    'riboflavin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _niacinMgMeta = const VerificationMeta(
    'niacinMg',
  );
  @override
  late final GeneratedColumn<double> niacinMg = GeneratedColumn<double>(
    'niacin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FoodSource, int> source =
      GeneratedColumn<int>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<FoodSource>($FoodsTable.$convertersource);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usualGramsMeta = const VerificationMeta(
    'usualGrams',
  );
  @override
  late final GeneratedColumn<double> usualGrams = GeneratedColumn<double>(
    'usual_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    energyKcal,
    proteinG,
    carbohydrateG,
    sugarG,
    fiberG,
    fatG,
    saturatedFatG,
    sodiumMg,
    cholesterolMg,
    potassiumMg,
    calciumMg,
    phosphorusMg,
    ironMg,
    zincMg,
    copperMg,
    vitaminAUg,
    thiaminMg,
    riboflavinMg,
    niacinMg,
    vitaminCMg,
    id,
    name,
    source,
    barcode,
    usualGrams,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('energy_kcal')) {
      context.handle(
        _energyKcalMeta,
        energyKcal.isAcceptableOrUnknown(data['energy_kcal']!, _energyKcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbohydrate_g')) {
      context.handle(
        _carbohydrateGMeta,
        carbohydrateG.isAcceptableOrUnknown(
          data['carbohydrate_g']!,
          _carbohydrateGMeta,
        ),
      );
    }
    if (data.containsKey('sugar_g')) {
      context.handle(
        _sugarGMeta,
        sugarG.isAcceptableOrUnknown(data['sugar_g']!, _sugarGMeta),
      );
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('saturated_fat_g')) {
      context.handle(
        _saturatedFatGMeta,
        saturatedFatG.isAcceptableOrUnknown(
          data['saturated_fat_g']!,
          _saturatedFatGMeta,
        ),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('cholesterol_mg')) {
      context.handle(
        _cholesterolMgMeta,
        cholesterolMg.isAcceptableOrUnknown(
          data['cholesterol_mg']!,
          _cholesterolMgMeta,
        ),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('phosphorus_mg')) {
      context.handle(
        _phosphorusMgMeta,
        phosphorusMg.isAcceptableOrUnknown(
          data['phosphorus_mg']!,
          _phosphorusMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('zinc_mg')) {
      context.handle(
        _zincMgMeta,
        zincMg.isAcceptableOrUnknown(data['zinc_mg']!, _zincMgMeta),
      );
    }
    if (data.containsKey('copper_mg')) {
      context.handle(
        _copperMgMeta,
        copperMg.isAcceptableOrUnknown(data['copper_mg']!, _copperMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('thiamin_mg')) {
      context.handle(
        _thiaminMgMeta,
        thiaminMg.isAcceptableOrUnknown(data['thiamin_mg']!, _thiaminMgMeta),
      );
    }
    if (data.containsKey('riboflavin_mg')) {
      context.handle(
        _riboflavinMgMeta,
        riboflavinMg.isAcceptableOrUnknown(
          data['riboflavin_mg']!,
          _riboflavinMgMeta,
        ),
      );
    }
    if (data.containsKey('niacin_mg')) {
      context.handle(
        _niacinMgMeta,
        niacinMg.isAcceptableOrUnknown(data['niacin_mg']!, _niacinMgMeta),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('usual_grams')) {
      context.handle(
        _usualGramsMeta,
        usualGrams.isAcceptableOrUnknown(data['usual_grams']!, _usualGramsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodRow(
      energyKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy_kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
      carbohydrateG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbohydrate_g'],
      ),
      sugarG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar_g'],
      ),
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      ),
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      ),
      saturatedFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saturated_fat_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      cholesterolMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      phosphorusMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}phosphorus_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      zincMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zinc_mg'],
      ),
      copperMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}copper_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      thiaminMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thiamin_mg'],
      ),
      riboflavinMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}riboflavin_mg'],
      ),
      niacinMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}niacin_mg'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: $FoodsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}source'],
        )!,
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      usualGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}usual_grams'],
      ),
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FoodSource, int, int> $convertersource =
      const EnumIndexConverter<FoodSource>(FoodSource.values);
}

class FoodRow extends DataClass implements Insertable<FoodRow> {
  final double? energyKcal;
  final double? proteinG;
  final double? carbohydrateG;
  final double? sugarG;
  final double? fiberG;
  final double? fatG;
  final double? saturatedFatG;
  final double? sodiumMg;
  final double? cholesterolMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? phosphorusMg;
  final double? ironMg;
  final double? zincMg;
  final double? copperMg;
  final double? vitaminAUg;
  final double? thiaminMg;
  final double? riboflavinMg;
  final double? niacinMg;
  final double? vitaminCMg;
  final int id;
  final String name;
  final FoodSource source;
  final String? barcode;

  /// The Usual portion in grams: the default Serving of a Saved Food. NULL: none set.
  final double? usualGrams;
  const FoodRow({
    this.energyKcal,
    this.proteinG,
    this.carbohydrateG,
    this.sugarG,
    this.fiberG,
    this.fatG,
    this.saturatedFatG,
    this.sodiumMg,
    this.cholesterolMg,
    this.potassiumMg,
    this.calciumMg,
    this.phosphorusMg,
    this.ironMg,
    this.zincMg,
    this.copperMg,
    this.vitaminAUg,
    this.thiaminMg,
    this.riboflavinMg,
    this.niacinMg,
    this.vitaminCMg,
    required this.id,
    required this.name,
    required this.source,
    this.barcode,
    this.usualGrams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || energyKcal != null) {
      map['energy_kcal'] = Variable<double>(energyKcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    if (!nullToAbsent || carbohydrateG != null) {
      map['carbohydrate_g'] = Variable<double>(carbohydrateG);
    }
    if (!nullToAbsent || sugarG != null) {
      map['sugar_g'] = Variable<double>(sugarG);
    }
    if (!nullToAbsent || fiberG != null) {
      map['fiber_g'] = Variable<double>(fiberG);
    }
    if (!nullToAbsent || fatG != null) {
      map['fat_g'] = Variable<double>(fatG);
    }
    if (!nullToAbsent || saturatedFatG != null) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || cholesterolMg != null) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || phosphorusMg != null) {
      map['phosphorus_mg'] = Variable<double>(phosphorusMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || zincMg != null) {
      map['zinc_mg'] = Variable<double>(zincMg);
    }
    if (!nullToAbsent || copperMg != null) {
      map['copper_mg'] = Variable<double>(copperMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || thiaminMg != null) {
      map['thiamin_mg'] = Variable<double>(thiaminMg);
    }
    if (!nullToAbsent || riboflavinMg != null) {
      map['riboflavin_mg'] = Variable<double>(riboflavinMg);
    }
    if (!nullToAbsent || niacinMg != null) {
      map['niacin_mg'] = Variable<double>(niacinMg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['source'] = Variable<int>($FoodsTable.$convertersource.toSql(source));
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || usualGrams != null) {
      map['usual_grams'] = Variable<double>(usualGrams);
    }
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      energyKcal: energyKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(energyKcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      carbohydrateG: carbohydrateG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbohydrateG),
      sugarG: sugarG == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarG),
      fiberG: fiberG == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberG),
      fatG: fatG == null && nullToAbsent ? const Value.absent() : Value(fatG),
      saturatedFatG: saturatedFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(saturatedFatG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      cholesterolMg: cholesterolMg == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      phosphorusMg: phosphorusMg == null && nullToAbsent
          ? const Value.absent()
          : Value(phosphorusMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      zincMg: zincMg == null && nullToAbsent
          ? const Value.absent()
          : Value(zincMg),
      copperMg: copperMg == null && nullToAbsent
          ? const Value.absent()
          : Value(copperMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      thiaminMg: thiaminMg == null && nullToAbsent
          ? const Value.absent()
          : Value(thiaminMg),
      riboflavinMg: riboflavinMg == null && nullToAbsent
          ? const Value.absent()
          : Value(riboflavinMg),
      niacinMg: niacinMg == null && nullToAbsent
          ? const Value.absent()
          : Value(niacinMg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      id: Value(id),
      name: Value(name),
      source: Value(source),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      usualGrams: usualGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(usualGrams),
    );
  }

  factory FoodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodRow(
      energyKcal: serializer.fromJson<double?>(json['energyKcal']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
      carbohydrateG: serializer.fromJson<double?>(json['carbohydrateG']),
      sugarG: serializer.fromJson<double?>(json['sugarG']),
      fiberG: serializer.fromJson<double?>(json['fiberG']),
      fatG: serializer.fromJson<double?>(json['fatG']),
      saturatedFatG: serializer.fromJson<double?>(json['saturatedFatG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      cholesterolMg: serializer.fromJson<double?>(json['cholesterolMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      phosphorusMg: serializer.fromJson<double?>(json['phosphorusMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      zincMg: serializer.fromJson<double?>(json['zincMg']),
      copperMg: serializer.fromJson<double?>(json['copperMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      thiaminMg: serializer.fromJson<double?>(json['thiaminMg']),
      riboflavinMg: serializer.fromJson<double?>(json['riboflavinMg']),
      niacinMg: serializer.fromJson<double?>(json['niacinMg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      source: $FoodsTable.$convertersource.fromJson(
        serializer.fromJson<int>(json['source']),
      ),
      barcode: serializer.fromJson<String?>(json['barcode']),
      usualGrams: serializer.fromJson<double?>(json['usualGrams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'energyKcal': serializer.toJson<double?>(energyKcal),
      'proteinG': serializer.toJson<double?>(proteinG),
      'carbohydrateG': serializer.toJson<double?>(carbohydrateG),
      'sugarG': serializer.toJson<double?>(sugarG),
      'fiberG': serializer.toJson<double?>(fiberG),
      'fatG': serializer.toJson<double?>(fatG),
      'saturatedFatG': serializer.toJson<double?>(saturatedFatG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'cholesterolMg': serializer.toJson<double?>(cholesterolMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'phosphorusMg': serializer.toJson<double?>(phosphorusMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'zincMg': serializer.toJson<double?>(zincMg),
      'copperMg': serializer.toJson<double?>(copperMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'thiaminMg': serializer.toJson<double?>(thiaminMg),
      'riboflavinMg': serializer.toJson<double?>(riboflavinMg),
      'niacinMg': serializer.toJson<double?>(niacinMg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<int>(
        $FoodsTable.$convertersource.toJson(source),
      ),
      'barcode': serializer.toJson<String?>(barcode),
      'usualGrams': serializer.toJson<double?>(usualGrams),
    };
  }

  FoodRow copyWith({
    Value<double?> energyKcal = const Value.absent(),
    Value<double?> proteinG = const Value.absent(),
    Value<double?> carbohydrateG = const Value.absent(),
    Value<double?> sugarG = const Value.absent(),
    Value<double?> fiberG = const Value.absent(),
    Value<double?> fatG = const Value.absent(),
    Value<double?> saturatedFatG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> cholesterolMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> phosphorusMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> zincMg = const Value.absent(),
    Value<double?> copperMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> thiaminMg = const Value.absent(),
    Value<double?> riboflavinMg = const Value.absent(),
    Value<double?> niacinMg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    int? id,
    String? name,
    FoodSource? source,
    Value<String?> barcode = const Value.absent(),
    Value<double?> usualGrams = const Value.absent(),
  }) => FoodRow(
    energyKcal: energyKcal.present ? energyKcal.value : this.energyKcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    carbohydrateG: carbohydrateG.present
        ? carbohydrateG.value
        : this.carbohydrateG,
    sugarG: sugarG.present ? sugarG.value : this.sugarG,
    fiberG: fiberG.present ? fiberG.value : this.fiberG,
    fatG: fatG.present ? fatG.value : this.fatG,
    saturatedFatG: saturatedFatG.present
        ? saturatedFatG.value
        : this.saturatedFatG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    cholesterolMg: cholesterolMg.present
        ? cholesterolMg.value
        : this.cholesterolMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    phosphorusMg: phosphorusMg.present ? phosphorusMg.value : this.phosphorusMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    zincMg: zincMg.present ? zincMg.value : this.zincMg,
    copperMg: copperMg.present ? copperMg.value : this.copperMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    thiaminMg: thiaminMg.present ? thiaminMg.value : this.thiaminMg,
    riboflavinMg: riboflavinMg.present ? riboflavinMg.value : this.riboflavinMg,
    niacinMg: niacinMg.present ? niacinMg.value : this.niacinMg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    id: id ?? this.id,
    name: name ?? this.name,
    source: source ?? this.source,
    barcode: barcode.present ? barcode.value : this.barcode,
    usualGrams: usualGrams.present ? usualGrams.value : this.usualGrams,
  );
  FoodRow copyWithCompanion(FoodsCompanion data) {
    return FoodRow(
      energyKcal: data.energyKcal.present
          ? data.energyKcal.value
          : this.energyKcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbohydrateG: data.carbohydrateG.present
          ? data.carbohydrateG.value
          : this.carbohydrateG,
      sugarG: data.sugarG.present ? data.sugarG.value : this.sugarG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      saturatedFatG: data.saturatedFatG.present
          ? data.saturatedFatG.value
          : this.saturatedFatG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      cholesterolMg: data.cholesterolMg.present
          ? data.cholesterolMg.value
          : this.cholesterolMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      phosphorusMg: data.phosphorusMg.present
          ? data.phosphorusMg.value
          : this.phosphorusMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      zincMg: data.zincMg.present ? data.zincMg.value : this.zincMg,
      copperMg: data.copperMg.present ? data.copperMg.value : this.copperMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      thiaminMg: data.thiaminMg.present ? data.thiaminMg.value : this.thiaminMg,
      riboflavinMg: data.riboflavinMg.present
          ? data.riboflavinMg.value
          : this.riboflavinMg,
      niacinMg: data.niacinMg.present ? data.niacinMg.value : this.niacinMg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      usualGrams: data.usualGrams.present
          ? data.usualGrams.value
          : this.usualGrams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodRow(')
          ..write('energyKcal: $energyKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbohydrateG: $carbohydrateG, ')
          ..write('sugarG: $sugarG, ')
          ..write('fiberG: $fiberG, ')
          ..write('fatG: $fatG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('phosphorusMg: $phosphorusMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('copperMg: $copperMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('thiaminMg: $thiaminMg, ')
          ..write('riboflavinMg: $riboflavinMg, ')
          ..write('niacinMg: $niacinMg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('barcode: $barcode, ')
          ..write('usualGrams: $usualGrams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    energyKcal,
    proteinG,
    carbohydrateG,
    sugarG,
    fiberG,
    fatG,
    saturatedFatG,
    sodiumMg,
    cholesterolMg,
    potassiumMg,
    calciumMg,
    phosphorusMg,
    ironMg,
    zincMg,
    copperMg,
    vitaminAUg,
    thiaminMg,
    riboflavinMg,
    niacinMg,
    vitaminCMg,
    id,
    name,
    source,
    barcode,
    usualGrams,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodRow &&
          other.energyKcal == this.energyKcal &&
          other.proteinG == this.proteinG &&
          other.carbohydrateG == this.carbohydrateG &&
          other.sugarG == this.sugarG &&
          other.fiberG == this.fiberG &&
          other.fatG == this.fatG &&
          other.saturatedFatG == this.saturatedFatG &&
          other.sodiumMg == this.sodiumMg &&
          other.cholesterolMg == this.cholesterolMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.phosphorusMg == this.phosphorusMg &&
          other.ironMg == this.ironMg &&
          other.zincMg == this.zincMg &&
          other.copperMg == this.copperMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.thiaminMg == this.thiaminMg &&
          other.riboflavinMg == this.riboflavinMg &&
          other.niacinMg == this.niacinMg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.id == this.id &&
          other.name == this.name &&
          other.source == this.source &&
          other.barcode == this.barcode &&
          other.usualGrams == this.usualGrams);
}

class FoodsCompanion extends UpdateCompanion<FoodRow> {
  final Value<double?> energyKcal;
  final Value<double?> proteinG;
  final Value<double?> carbohydrateG;
  final Value<double?> sugarG;
  final Value<double?> fiberG;
  final Value<double?> fatG;
  final Value<double?> saturatedFatG;
  final Value<double?> sodiumMg;
  final Value<double?> cholesterolMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> phosphorusMg;
  final Value<double?> ironMg;
  final Value<double?> zincMg;
  final Value<double?> copperMg;
  final Value<double?> vitaminAUg;
  final Value<double?> thiaminMg;
  final Value<double?> riboflavinMg;
  final Value<double?> niacinMg;
  final Value<double?> vitaminCMg;
  final Value<int> id;
  final Value<String> name;
  final Value<FoodSource> source;
  final Value<String?> barcode;
  final Value<double?> usualGrams;
  const FoodsCompanion({
    this.energyKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbohydrateG = const Value.absent(),
    this.sugarG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.phosphorusMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.copperMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.thiaminMg = const Value.absent(),
    this.riboflavinMg = const Value.absent(),
    this.niacinMg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.barcode = const Value.absent(),
    this.usualGrams = const Value.absent(),
  });
  FoodsCompanion.insert({
    this.energyKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbohydrateG = const Value.absent(),
    this.sugarG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.phosphorusMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.copperMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.thiaminMg = const Value.absent(),
    this.riboflavinMg = const Value.absent(),
    this.niacinMg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    required FoodSource source,
    this.barcode = const Value.absent(),
    this.usualGrams = const Value.absent(),
  }) : name = Value(name),
       source = Value(source);
  static Insertable<FoodRow> custom({
    Expression<double>? energyKcal,
    Expression<double>? proteinG,
    Expression<double>? carbohydrateG,
    Expression<double>? sugarG,
    Expression<double>? fiberG,
    Expression<double>? fatG,
    Expression<double>? saturatedFatG,
    Expression<double>? sodiumMg,
    Expression<double>? cholesterolMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? phosphorusMg,
    Expression<double>? ironMg,
    Expression<double>? zincMg,
    Expression<double>? copperMg,
    Expression<double>? vitaminAUg,
    Expression<double>? thiaminMg,
    Expression<double>? riboflavinMg,
    Expression<double>? niacinMg,
    Expression<double>? vitaminCMg,
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? source,
    Expression<String>? barcode,
    Expression<double>? usualGrams,
  }) {
    return RawValuesInsertable({
      if (energyKcal != null) 'energy_kcal': energyKcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbohydrateG != null) 'carbohydrate_g': carbohydrateG,
      if (sugarG != null) 'sugar_g': sugarG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (fatG != null) 'fat_g': fatG,
      if (saturatedFatG != null) 'saturated_fat_g': saturatedFatG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (cholesterolMg != null) 'cholesterol_mg': cholesterolMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (phosphorusMg != null) 'phosphorus_mg': phosphorusMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (zincMg != null) 'zinc_mg': zincMg,
      if (copperMg != null) 'copper_mg': copperMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (thiaminMg != null) 'thiamin_mg': thiaminMg,
      if (riboflavinMg != null) 'riboflavin_mg': riboflavinMg,
      if (niacinMg != null) 'niacin_mg': niacinMg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (barcode != null) 'barcode': barcode,
      if (usualGrams != null) 'usual_grams': usualGrams,
    });
  }

  FoodsCompanion copyWith({
    Value<double?>? energyKcal,
    Value<double?>? proteinG,
    Value<double?>? carbohydrateG,
    Value<double?>? sugarG,
    Value<double?>? fiberG,
    Value<double?>? fatG,
    Value<double?>? saturatedFatG,
    Value<double?>? sodiumMg,
    Value<double?>? cholesterolMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? phosphorusMg,
    Value<double?>? ironMg,
    Value<double?>? zincMg,
    Value<double?>? copperMg,
    Value<double?>? vitaminAUg,
    Value<double?>? thiaminMg,
    Value<double?>? riboflavinMg,
    Value<double?>? niacinMg,
    Value<double?>? vitaminCMg,
    Value<int>? id,
    Value<String>? name,
    Value<FoodSource>? source,
    Value<String?>? barcode,
    Value<double?>? usualGrams,
  }) {
    return FoodsCompanion(
      energyKcal: energyKcal ?? this.energyKcal,
      proteinG: proteinG ?? this.proteinG,
      carbohydrateG: carbohydrateG ?? this.carbohydrateG,
      sugarG: sugarG ?? this.sugarG,
      fiberG: fiberG ?? this.fiberG,
      fatG: fatG ?? this.fatG,
      saturatedFatG: saturatedFatG ?? this.saturatedFatG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      cholesterolMg: cholesterolMg ?? this.cholesterolMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      phosphorusMg: phosphorusMg ?? this.phosphorusMg,
      ironMg: ironMg ?? this.ironMg,
      zincMg: zincMg ?? this.zincMg,
      copperMg: copperMg ?? this.copperMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      thiaminMg: thiaminMg ?? this.thiaminMg,
      riboflavinMg: riboflavinMg ?? this.riboflavinMg,
      niacinMg: niacinMg ?? this.niacinMg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      id: id ?? this.id,
      name: name ?? this.name,
      source: source ?? this.source,
      barcode: barcode ?? this.barcode,
      usualGrams: usualGrams ?? this.usualGrams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (energyKcal.present) {
      map['energy_kcal'] = Variable<double>(energyKcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbohydrateG.present) {
      map['carbohydrate_g'] = Variable<double>(carbohydrateG.value);
    }
    if (sugarG.present) {
      map['sugar_g'] = Variable<double>(sugarG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (saturatedFatG.present) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (cholesterolMg.present) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (phosphorusMg.present) {
      map['phosphorus_mg'] = Variable<double>(phosphorusMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (zincMg.present) {
      map['zinc_mg'] = Variable<double>(zincMg.value);
    }
    if (copperMg.present) {
      map['copper_mg'] = Variable<double>(copperMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (thiaminMg.present) {
      map['thiamin_mg'] = Variable<double>(thiaminMg.value);
    }
    if (riboflavinMg.present) {
      map['riboflavin_mg'] = Variable<double>(riboflavinMg.value);
    }
    if (niacinMg.present) {
      map['niacin_mg'] = Variable<double>(niacinMg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(
        $FoodsTable.$convertersource.toSql(source.value),
      );
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (usualGrams.present) {
      map['usual_grams'] = Variable<double>(usualGrams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('energyKcal: $energyKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbohydrateG: $carbohydrateG, ')
          ..write('sugarG: $sugarG, ')
          ..write('fiberG: $fiberG, ')
          ..write('fatG: $fatG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('phosphorusMg: $phosphorusMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('copperMg: $copperMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('thiaminMg: $thiaminMg, ')
          ..write('riboflavinMg: $riboflavinMg, ')
          ..write('niacinMg: $niacinMg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('barcode: $barcode, ')
          ..write('usualGrams: $usualGrams')
          ..write(')'))
        .toString();
  }
}

class $MealSlotsTable extends MealSlots
    with TableInfo<$MealSlotsTable, MealSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $MealSlotsTable createAlias(String alias) {
    return $MealSlotsTable(attachedDatabase, alias);
  }
}

class MealSlot extends DataClass implements Insertable<MealSlot> {
  final int id;
  final String name;
  final int position;
  const MealSlot({
    required this.id,
    required this.name,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    return map;
  }

  MealSlotsCompanion toCompanion(bool nullToAbsent) {
    return MealSlotsCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
    );
  }

  factory MealSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealSlot(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
    };
  }

  MealSlot copyWith({int? id, String? name, int? position}) => MealSlot(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
  );
  MealSlot copyWithCompanion(MealSlotsCompanion data) {
    return MealSlot(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealSlot(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealSlot &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position);
}

class MealSlotsCompanion extends UpdateCompanion<MealSlot> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  const MealSlotsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
  });
  MealSlotsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int position,
  }) : name = Value(name),
       position = Value(position);
  static Insertable<MealSlot> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
    });
  }

  MealSlotsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
  }) {
    return MealSlotsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealSlotsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $SkippedMealSlotsTable extends SkippedMealSlots
    with TableInfo<$SkippedMealSlotsTable, SkippedMealSlotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkippedMealSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_slots (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [day, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skipped_meal_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<SkippedMealSlotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, slot};
  @override
  SkippedMealSlotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkippedMealSlotRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $SkippedMealSlotsTable createAlias(String alias) {
    return $SkippedMealSlotsTable(attachedDatabase, alias);
  }
}

class SkippedMealSlotRow extends DataClass
    implements Insertable<SkippedMealSlotRow> {
  final DateTime day;
  final int slot;
  const SkippedMealSlotRow({required this.day, required this.slot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<DateTime>(day);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  SkippedMealSlotsCompanion toCompanion(bool nullToAbsent) {
    return SkippedMealSlotsCompanion(day: Value(day), slot: Value(slot));
  }

  factory SkippedMealSlotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkippedMealSlotRow(
      day: serializer.fromJson<DateTime>(json['day']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<DateTime>(day),
      'slot': serializer.toJson<int>(slot),
    };
  }

  SkippedMealSlotRow copyWith({DateTime? day, int? slot}) =>
      SkippedMealSlotRow(day: day ?? this.day, slot: slot ?? this.slot);
  SkippedMealSlotRow copyWithCompanion(SkippedMealSlotsCompanion data) {
    return SkippedMealSlotRow(
      day: data.day.present ? data.day.value : this.day,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkippedMealSlotRow(')
          ..write('day: $day, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkippedMealSlotRow &&
          other.day == this.day &&
          other.slot == this.slot);
}

class SkippedMealSlotsCompanion extends UpdateCompanion<SkippedMealSlotRow> {
  final Value<DateTime> day;
  final Value<int> slot;
  final Value<int> rowid;
  const SkippedMealSlotsCompanion({
    this.day = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SkippedMealSlotsCompanion.insert({
    required DateTime day,
    required int slot,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       slot = Value(slot);
  static Insertable<SkippedMealSlotRow> custom({
    Expression<DateTime>? day,
    Expression<int>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SkippedMealSlotsCompanion copyWith({
    Value<DateTime>? day,
    Value<int>? slot,
    Value<int>? rowid,
  }) {
    return SkippedMealSlotsCompanion(
      day: day ?? this.day,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkippedMealSlotsCompanion(')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodLogEntriesTable extends FoodLogEntries
    with TableInfo<$FoodLogEntriesTable, FoodLogEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodLogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _energyKcalMeta = const VerificationMeta(
    'energyKcal',
  );
  @override
  late final GeneratedColumn<double> energyKcal = GeneratedColumn<double>(
    'energy_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbohydrateGMeta = const VerificationMeta(
    'carbohydrateG',
  );
  @override
  late final GeneratedColumn<double> carbohydrateG = GeneratedColumn<double>(
    'carbohydrate_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sugarGMeta = const VerificationMeta('sugarG');
  @override
  late final GeneratedColumn<double> sugarG = GeneratedColumn<double>(
    'sugar_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saturatedFatGMeta = const VerificationMeta(
    'saturatedFatG',
  );
  @override
  late final GeneratedColumn<double> saturatedFatG = GeneratedColumn<double>(
    'saturated_fat_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cholesterolMgMeta = const VerificationMeta(
    'cholesterolMg',
  );
  @override
  late final GeneratedColumn<double> cholesterolMg = GeneratedColumn<double>(
    'cholesterol_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phosphorusMgMeta = const VerificationMeta(
    'phosphorusMg',
  );
  @override
  late final GeneratedColumn<double> phosphorusMg = GeneratedColumn<double>(
    'phosphorus_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zincMgMeta = const VerificationMeta('zincMg');
  @override
  late final GeneratedColumn<double> zincMg = GeneratedColumn<double>(
    'zinc_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _copperMgMeta = const VerificationMeta(
    'copperMg',
  );
  @override
  late final GeneratedColumn<double> copperMg = GeneratedColumn<double>(
    'copper_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thiaminMgMeta = const VerificationMeta(
    'thiaminMg',
  );
  @override
  late final GeneratedColumn<double> thiaminMg = GeneratedColumn<double>(
    'thiamin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _riboflavinMgMeta = const VerificationMeta(
    'riboflavinMg',
  );
  @override
  late final GeneratedColumn<double> riboflavinMg = GeneratedColumn<double>(
    'riboflavin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _niacinMgMeta = const VerificationMeta(
    'niacinMg',
  );
  @override
  late final GeneratedColumn<double> niacinMg = GeneratedColumn<double>(
    'niacin_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _foodNameMeta = const VerificationMeta(
    'foodName',
  );
  @override
  late final GeneratedColumn<String> foodName = GeneratedColumn<String>(
    'food_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FoodSource, int> source =
      GeneratedColumn<int>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<FoodSource>($FoodLogEntriesTable.$convertersource);
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eatenAtMeta = const VerificationMeta(
    'eatenAt',
  );
  @override
  late final GeneratedColumn<DateTime> eatenAt = GeneratedColumn<DateTime>(
    'eaten_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_slots (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    energyKcal,
    proteinG,
    carbohydrateG,
    sugarG,
    fiberG,
    fatG,
    saturatedFatG,
    sodiumMg,
    cholesterolMg,
    potassiumMg,
    calciumMg,
    phosphorusMg,
    ironMg,
    zincMg,
    copperMg,
    vitaminAUg,
    thiaminMg,
    riboflavinMg,
    niacinMg,
    vitaminCMg,
    id,
    foodId,
    foodName,
    source,
    grams,
    eatenAt,
    slot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodLogEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('energy_kcal')) {
      context.handle(
        _energyKcalMeta,
        energyKcal.isAcceptableOrUnknown(data['energy_kcal']!, _energyKcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbohydrate_g')) {
      context.handle(
        _carbohydrateGMeta,
        carbohydrateG.isAcceptableOrUnknown(
          data['carbohydrate_g']!,
          _carbohydrateGMeta,
        ),
      );
    }
    if (data.containsKey('sugar_g')) {
      context.handle(
        _sugarGMeta,
        sugarG.isAcceptableOrUnknown(data['sugar_g']!, _sugarGMeta),
      );
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('saturated_fat_g')) {
      context.handle(
        _saturatedFatGMeta,
        saturatedFatG.isAcceptableOrUnknown(
          data['saturated_fat_g']!,
          _saturatedFatGMeta,
        ),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('cholesterol_mg')) {
      context.handle(
        _cholesterolMgMeta,
        cholesterolMg.isAcceptableOrUnknown(
          data['cholesterol_mg']!,
          _cholesterolMgMeta,
        ),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('phosphorus_mg')) {
      context.handle(
        _phosphorusMgMeta,
        phosphorusMg.isAcceptableOrUnknown(
          data['phosphorus_mg']!,
          _phosphorusMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('zinc_mg')) {
      context.handle(
        _zincMgMeta,
        zincMg.isAcceptableOrUnknown(data['zinc_mg']!, _zincMgMeta),
      );
    }
    if (data.containsKey('copper_mg')) {
      context.handle(
        _copperMgMeta,
        copperMg.isAcceptableOrUnknown(data['copper_mg']!, _copperMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('thiamin_mg')) {
      context.handle(
        _thiaminMgMeta,
        thiaminMg.isAcceptableOrUnknown(data['thiamin_mg']!, _thiaminMgMeta),
      );
    }
    if (data.containsKey('riboflavin_mg')) {
      context.handle(
        _riboflavinMgMeta,
        riboflavinMg.isAcceptableOrUnknown(
          data['riboflavin_mg']!,
          _riboflavinMgMeta,
        ),
      );
    }
    if (data.containsKey('niacin_mg')) {
      context.handle(
        _niacinMgMeta,
        niacinMg.isAcceptableOrUnknown(data['niacin_mg']!, _niacinMgMeta),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('food_name')) {
      context.handle(
        _foodNameMeta,
        foodName.isAcceptableOrUnknown(data['food_name']!, _foodNameMeta),
      );
    } else if (isInserting) {
      context.missing(_foodNameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('eaten_at')) {
      context.handle(
        _eatenAtMeta,
        eatenAt.isAcceptableOrUnknown(data['eaten_at']!, _eatenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_eatenAtMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodLogEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodLogEntryRow(
      energyKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy_kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
      carbohydrateG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbohydrate_g'],
      ),
      sugarG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar_g'],
      ),
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      ),
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      ),
      saturatedFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saturated_fat_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      cholesterolMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cholesterol_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      phosphorusMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}phosphorus_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      zincMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zinc_mg'],
      ),
      copperMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}copper_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      thiaminMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thiamin_mg'],
      ),
      riboflavinMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}riboflavin_mg'],
      ),
      niacinMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}niacin_mg'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      foodName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_name'],
      )!,
      source: $FoodLogEntriesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}source'],
        )!,
      ),
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      eatenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eaten_at'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $FoodLogEntriesTable createAlias(String alias) {
    return $FoodLogEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FoodSource, int, int> $convertersource =
      const EnumIndexConverter<FoodSource>(FoodSource.values);
}

class FoodLogEntryRow extends DataClass implements Insertable<FoodLogEntryRow> {
  final double? energyKcal;
  final double? proteinG;
  final double? carbohydrateG;
  final double? sugarG;
  final double? fiberG;
  final double? fatG;
  final double? saturatedFatG;
  final double? sodiumMg;
  final double? cholesterolMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? phosphorusMg;
  final double? ironMg;
  final double? zincMg;
  final double? copperMg;
  final double? vitaminAUg;
  final double? thiaminMg;
  final double? riboflavinMg;
  final double? niacinMg;
  final double? vitaminCMg;
  final int id;
  final int? foodId;
  final String foodName;
  final FoodSource source;
  final double grams;
  final DateTime eatenAt;

  /// A [MealSlots] id.
  final int slot;
  const FoodLogEntryRow({
    this.energyKcal,
    this.proteinG,
    this.carbohydrateG,
    this.sugarG,
    this.fiberG,
    this.fatG,
    this.saturatedFatG,
    this.sodiumMg,
    this.cholesterolMg,
    this.potassiumMg,
    this.calciumMg,
    this.phosphorusMg,
    this.ironMg,
    this.zincMg,
    this.copperMg,
    this.vitaminAUg,
    this.thiaminMg,
    this.riboflavinMg,
    this.niacinMg,
    this.vitaminCMg,
    required this.id,
    this.foodId,
    required this.foodName,
    required this.source,
    required this.grams,
    required this.eatenAt,
    required this.slot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || energyKcal != null) {
      map['energy_kcal'] = Variable<double>(energyKcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    if (!nullToAbsent || carbohydrateG != null) {
      map['carbohydrate_g'] = Variable<double>(carbohydrateG);
    }
    if (!nullToAbsent || sugarG != null) {
      map['sugar_g'] = Variable<double>(sugarG);
    }
    if (!nullToAbsent || fiberG != null) {
      map['fiber_g'] = Variable<double>(fiberG);
    }
    if (!nullToAbsent || fatG != null) {
      map['fat_g'] = Variable<double>(fatG);
    }
    if (!nullToAbsent || saturatedFatG != null) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || cholesterolMg != null) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || phosphorusMg != null) {
      map['phosphorus_mg'] = Variable<double>(phosphorusMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || zincMg != null) {
      map['zinc_mg'] = Variable<double>(zincMg);
    }
    if (!nullToAbsent || copperMg != null) {
      map['copper_mg'] = Variable<double>(copperMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || thiaminMg != null) {
      map['thiamin_mg'] = Variable<double>(thiaminMg);
    }
    if (!nullToAbsent || riboflavinMg != null) {
      map['riboflavin_mg'] = Variable<double>(riboflavinMg);
    }
    if (!nullToAbsent || niacinMg != null) {
      map['niacin_mg'] = Variable<double>(niacinMg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    map['food_name'] = Variable<String>(foodName);
    {
      map['source'] = Variable<int>(
        $FoodLogEntriesTable.$convertersource.toSql(source),
      );
    }
    map['grams'] = Variable<double>(grams);
    map['eaten_at'] = Variable<DateTime>(eatenAt);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  FoodLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodLogEntriesCompanion(
      energyKcal: energyKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(energyKcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      carbohydrateG: carbohydrateG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbohydrateG),
      sugarG: sugarG == null && nullToAbsent
          ? const Value.absent()
          : Value(sugarG),
      fiberG: fiberG == null && nullToAbsent
          ? const Value.absent()
          : Value(fiberG),
      fatG: fatG == null && nullToAbsent ? const Value.absent() : Value(fatG),
      saturatedFatG: saturatedFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(saturatedFatG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      cholesterolMg: cholesterolMg == null && nullToAbsent
          ? const Value.absent()
          : Value(cholesterolMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      phosphorusMg: phosphorusMg == null && nullToAbsent
          ? const Value.absent()
          : Value(phosphorusMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      zincMg: zincMg == null && nullToAbsent
          ? const Value.absent()
          : Value(zincMg),
      copperMg: copperMg == null && nullToAbsent
          ? const Value.absent()
          : Value(copperMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      thiaminMg: thiaminMg == null && nullToAbsent
          ? const Value.absent()
          : Value(thiaminMg),
      riboflavinMg: riboflavinMg == null && nullToAbsent
          ? const Value.absent()
          : Value(riboflavinMg),
      niacinMg: niacinMg == null && nullToAbsent
          ? const Value.absent()
          : Value(niacinMg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      id: Value(id),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      foodName: Value(foodName),
      source: Value(source),
      grams: Value(grams),
      eatenAt: Value(eatenAt),
      slot: Value(slot),
    );
  }

  factory FoodLogEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodLogEntryRow(
      energyKcal: serializer.fromJson<double?>(json['energyKcal']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
      carbohydrateG: serializer.fromJson<double?>(json['carbohydrateG']),
      sugarG: serializer.fromJson<double?>(json['sugarG']),
      fiberG: serializer.fromJson<double?>(json['fiberG']),
      fatG: serializer.fromJson<double?>(json['fatG']),
      saturatedFatG: serializer.fromJson<double?>(json['saturatedFatG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      cholesterolMg: serializer.fromJson<double?>(json['cholesterolMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      phosphorusMg: serializer.fromJson<double?>(json['phosphorusMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      zincMg: serializer.fromJson<double?>(json['zincMg']),
      copperMg: serializer.fromJson<double?>(json['copperMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      thiaminMg: serializer.fromJson<double?>(json['thiaminMg']),
      riboflavinMg: serializer.fromJson<double?>(json['riboflavinMg']),
      niacinMg: serializer.fromJson<double?>(json['niacinMg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      id: serializer.fromJson<int>(json['id']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      foodName: serializer.fromJson<String>(json['foodName']),
      source: $FoodLogEntriesTable.$convertersource.fromJson(
        serializer.fromJson<int>(json['source']),
      ),
      grams: serializer.fromJson<double>(json['grams']),
      eatenAt: serializer.fromJson<DateTime>(json['eatenAt']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'energyKcal': serializer.toJson<double?>(energyKcal),
      'proteinG': serializer.toJson<double?>(proteinG),
      'carbohydrateG': serializer.toJson<double?>(carbohydrateG),
      'sugarG': serializer.toJson<double?>(sugarG),
      'fiberG': serializer.toJson<double?>(fiberG),
      'fatG': serializer.toJson<double?>(fatG),
      'saturatedFatG': serializer.toJson<double?>(saturatedFatG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'cholesterolMg': serializer.toJson<double?>(cholesterolMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'phosphorusMg': serializer.toJson<double?>(phosphorusMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'zincMg': serializer.toJson<double?>(zincMg),
      'copperMg': serializer.toJson<double?>(copperMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'thiaminMg': serializer.toJson<double?>(thiaminMg),
      'riboflavinMg': serializer.toJson<double?>(riboflavinMg),
      'niacinMg': serializer.toJson<double?>(niacinMg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'id': serializer.toJson<int>(id),
      'foodId': serializer.toJson<int?>(foodId),
      'foodName': serializer.toJson<String>(foodName),
      'source': serializer.toJson<int>(
        $FoodLogEntriesTable.$convertersource.toJson(source),
      ),
      'grams': serializer.toJson<double>(grams),
      'eatenAt': serializer.toJson<DateTime>(eatenAt),
      'slot': serializer.toJson<int>(slot),
    };
  }

  FoodLogEntryRow copyWith({
    Value<double?> energyKcal = const Value.absent(),
    Value<double?> proteinG = const Value.absent(),
    Value<double?> carbohydrateG = const Value.absent(),
    Value<double?> sugarG = const Value.absent(),
    Value<double?> fiberG = const Value.absent(),
    Value<double?> fatG = const Value.absent(),
    Value<double?> saturatedFatG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> cholesterolMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> phosphorusMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> zincMg = const Value.absent(),
    Value<double?> copperMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> thiaminMg = const Value.absent(),
    Value<double?> riboflavinMg = const Value.absent(),
    Value<double?> niacinMg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    int? id,
    Value<int?> foodId = const Value.absent(),
    String? foodName,
    FoodSource? source,
    double? grams,
    DateTime? eatenAt,
    int? slot,
  }) => FoodLogEntryRow(
    energyKcal: energyKcal.present ? energyKcal.value : this.energyKcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    carbohydrateG: carbohydrateG.present
        ? carbohydrateG.value
        : this.carbohydrateG,
    sugarG: sugarG.present ? sugarG.value : this.sugarG,
    fiberG: fiberG.present ? fiberG.value : this.fiberG,
    fatG: fatG.present ? fatG.value : this.fatG,
    saturatedFatG: saturatedFatG.present
        ? saturatedFatG.value
        : this.saturatedFatG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    cholesterolMg: cholesterolMg.present
        ? cholesterolMg.value
        : this.cholesterolMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    phosphorusMg: phosphorusMg.present ? phosphorusMg.value : this.phosphorusMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    zincMg: zincMg.present ? zincMg.value : this.zincMg,
    copperMg: copperMg.present ? copperMg.value : this.copperMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    thiaminMg: thiaminMg.present ? thiaminMg.value : this.thiaminMg,
    riboflavinMg: riboflavinMg.present ? riboflavinMg.value : this.riboflavinMg,
    niacinMg: niacinMg.present ? niacinMg.value : this.niacinMg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    id: id ?? this.id,
    foodId: foodId.present ? foodId.value : this.foodId,
    foodName: foodName ?? this.foodName,
    source: source ?? this.source,
    grams: grams ?? this.grams,
    eatenAt: eatenAt ?? this.eatenAt,
    slot: slot ?? this.slot,
  );
  FoodLogEntryRow copyWithCompanion(FoodLogEntriesCompanion data) {
    return FoodLogEntryRow(
      energyKcal: data.energyKcal.present
          ? data.energyKcal.value
          : this.energyKcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbohydrateG: data.carbohydrateG.present
          ? data.carbohydrateG.value
          : this.carbohydrateG,
      sugarG: data.sugarG.present ? data.sugarG.value : this.sugarG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      saturatedFatG: data.saturatedFatG.present
          ? data.saturatedFatG.value
          : this.saturatedFatG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      cholesterolMg: data.cholesterolMg.present
          ? data.cholesterolMg.value
          : this.cholesterolMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      phosphorusMg: data.phosphorusMg.present
          ? data.phosphorusMg.value
          : this.phosphorusMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      zincMg: data.zincMg.present ? data.zincMg.value : this.zincMg,
      copperMg: data.copperMg.present ? data.copperMg.value : this.copperMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      thiaminMg: data.thiaminMg.present ? data.thiaminMg.value : this.thiaminMg,
      riboflavinMg: data.riboflavinMg.present
          ? data.riboflavinMg.value
          : this.riboflavinMg,
      niacinMg: data.niacinMg.present ? data.niacinMg.value : this.niacinMg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      id: data.id.present ? data.id.value : this.id,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      foodName: data.foodName.present ? data.foodName.value : this.foodName,
      source: data.source.present ? data.source.value : this.source,
      grams: data.grams.present ? data.grams.value : this.grams,
      eatenAt: data.eatenAt.present ? data.eatenAt.value : this.eatenAt,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodLogEntryRow(')
          ..write('energyKcal: $energyKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbohydrateG: $carbohydrateG, ')
          ..write('sugarG: $sugarG, ')
          ..write('fiberG: $fiberG, ')
          ..write('fatG: $fatG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('phosphorusMg: $phosphorusMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('copperMg: $copperMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('thiaminMg: $thiaminMg, ')
          ..write('riboflavinMg: $riboflavinMg, ')
          ..write('niacinMg: $niacinMg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('foodName: $foodName, ')
          ..write('source: $source, ')
          ..write('grams: $grams, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    energyKcal,
    proteinG,
    carbohydrateG,
    sugarG,
    fiberG,
    fatG,
    saturatedFatG,
    sodiumMg,
    cholesterolMg,
    potassiumMg,
    calciumMg,
    phosphorusMg,
    ironMg,
    zincMg,
    copperMg,
    vitaminAUg,
    thiaminMg,
    riboflavinMg,
    niacinMg,
    vitaminCMg,
    id,
    foodId,
    foodName,
    source,
    grams,
    eatenAt,
    slot,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodLogEntryRow &&
          other.energyKcal == this.energyKcal &&
          other.proteinG == this.proteinG &&
          other.carbohydrateG == this.carbohydrateG &&
          other.sugarG == this.sugarG &&
          other.fiberG == this.fiberG &&
          other.fatG == this.fatG &&
          other.saturatedFatG == this.saturatedFatG &&
          other.sodiumMg == this.sodiumMg &&
          other.cholesterolMg == this.cholesterolMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.phosphorusMg == this.phosphorusMg &&
          other.ironMg == this.ironMg &&
          other.zincMg == this.zincMg &&
          other.copperMg == this.copperMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.thiaminMg == this.thiaminMg &&
          other.riboflavinMg == this.riboflavinMg &&
          other.niacinMg == this.niacinMg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.id == this.id &&
          other.foodId == this.foodId &&
          other.foodName == this.foodName &&
          other.source == this.source &&
          other.grams == this.grams &&
          other.eatenAt == this.eatenAt &&
          other.slot == this.slot);
}

class FoodLogEntriesCompanion extends UpdateCompanion<FoodLogEntryRow> {
  final Value<double?> energyKcal;
  final Value<double?> proteinG;
  final Value<double?> carbohydrateG;
  final Value<double?> sugarG;
  final Value<double?> fiberG;
  final Value<double?> fatG;
  final Value<double?> saturatedFatG;
  final Value<double?> sodiumMg;
  final Value<double?> cholesterolMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> phosphorusMg;
  final Value<double?> ironMg;
  final Value<double?> zincMg;
  final Value<double?> copperMg;
  final Value<double?> vitaminAUg;
  final Value<double?> thiaminMg;
  final Value<double?> riboflavinMg;
  final Value<double?> niacinMg;
  final Value<double?> vitaminCMg;
  final Value<int> id;
  final Value<int?> foodId;
  final Value<String> foodName;
  final Value<FoodSource> source;
  final Value<double> grams;
  final Value<DateTime> eatenAt;
  final Value<int> slot;
  const FoodLogEntriesCompanion({
    this.energyKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbohydrateG = const Value.absent(),
    this.sugarG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.phosphorusMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.copperMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.thiaminMg = const Value.absent(),
    this.riboflavinMg = const Value.absent(),
    this.niacinMg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    this.foodName = const Value.absent(),
    this.source = const Value.absent(),
    this.grams = const Value.absent(),
    this.eatenAt = const Value.absent(),
    this.slot = const Value.absent(),
  });
  FoodLogEntriesCompanion.insert({
    this.energyKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbohydrateG = const Value.absent(),
    this.sugarG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.saturatedFatG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.cholesterolMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.phosphorusMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.zincMg = const Value.absent(),
    this.copperMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.thiaminMg = const Value.absent(),
    this.riboflavinMg = const Value.absent(),
    this.niacinMg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    required String foodName,
    required FoodSource source,
    required double grams,
    required DateTime eatenAt,
    required int slot,
  }) : foodName = Value(foodName),
       source = Value(source),
       grams = Value(grams),
       eatenAt = Value(eatenAt),
       slot = Value(slot);
  static Insertable<FoodLogEntryRow> custom({
    Expression<double>? energyKcal,
    Expression<double>? proteinG,
    Expression<double>? carbohydrateG,
    Expression<double>? sugarG,
    Expression<double>? fiberG,
    Expression<double>? fatG,
    Expression<double>? saturatedFatG,
    Expression<double>? sodiumMg,
    Expression<double>? cholesterolMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? phosphorusMg,
    Expression<double>? ironMg,
    Expression<double>? zincMg,
    Expression<double>? copperMg,
    Expression<double>? vitaminAUg,
    Expression<double>? thiaminMg,
    Expression<double>? riboflavinMg,
    Expression<double>? niacinMg,
    Expression<double>? vitaminCMg,
    Expression<int>? id,
    Expression<int>? foodId,
    Expression<String>? foodName,
    Expression<int>? source,
    Expression<double>? grams,
    Expression<DateTime>? eatenAt,
    Expression<int>? slot,
  }) {
    return RawValuesInsertable({
      if (energyKcal != null) 'energy_kcal': energyKcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbohydrateG != null) 'carbohydrate_g': carbohydrateG,
      if (sugarG != null) 'sugar_g': sugarG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (fatG != null) 'fat_g': fatG,
      if (saturatedFatG != null) 'saturated_fat_g': saturatedFatG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (cholesterolMg != null) 'cholesterol_mg': cholesterolMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (phosphorusMg != null) 'phosphorus_mg': phosphorusMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (zincMg != null) 'zinc_mg': zincMg,
      if (copperMg != null) 'copper_mg': copperMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (thiaminMg != null) 'thiamin_mg': thiaminMg,
      if (riboflavinMg != null) 'riboflavin_mg': riboflavinMg,
      if (niacinMg != null) 'niacin_mg': niacinMg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (id != null) 'id': id,
      if (foodId != null) 'food_id': foodId,
      if (foodName != null) 'food_name': foodName,
      if (source != null) 'source': source,
      if (grams != null) 'grams': grams,
      if (eatenAt != null) 'eaten_at': eatenAt,
      if (slot != null) 'slot': slot,
    });
  }

  FoodLogEntriesCompanion copyWith({
    Value<double?>? energyKcal,
    Value<double?>? proteinG,
    Value<double?>? carbohydrateG,
    Value<double?>? sugarG,
    Value<double?>? fiberG,
    Value<double?>? fatG,
    Value<double?>? saturatedFatG,
    Value<double?>? sodiumMg,
    Value<double?>? cholesterolMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? phosphorusMg,
    Value<double?>? ironMg,
    Value<double?>? zincMg,
    Value<double?>? copperMg,
    Value<double?>? vitaminAUg,
    Value<double?>? thiaminMg,
    Value<double?>? riboflavinMg,
    Value<double?>? niacinMg,
    Value<double?>? vitaminCMg,
    Value<int>? id,
    Value<int?>? foodId,
    Value<String>? foodName,
    Value<FoodSource>? source,
    Value<double>? grams,
    Value<DateTime>? eatenAt,
    Value<int>? slot,
  }) {
    return FoodLogEntriesCompanion(
      energyKcal: energyKcal ?? this.energyKcal,
      proteinG: proteinG ?? this.proteinG,
      carbohydrateG: carbohydrateG ?? this.carbohydrateG,
      sugarG: sugarG ?? this.sugarG,
      fiberG: fiberG ?? this.fiberG,
      fatG: fatG ?? this.fatG,
      saturatedFatG: saturatedFatG ?? this.saturatedFatG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      cholesterolMg: cholesterolMg ?? this.cholesterolMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      phosphorusMg: phosphorusMg ?? this.phosphorusMg,
      ironMg: ironMg ?? this.ironMg,
      zincMg: zincMg ?? this.zincMg,
      copperMg: copperMg ?? this.copperMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      thiaminMg: thiaminMg ?? this.thiaminMg,
      riboflavinMg: riboflavinMg ?? this.riboflavinMg,
      niacinMg: niacinMg ?? this.niacinMg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      foodName: foodName ?? this.foodName,
      source: source ?? this.source,
      grams: grams ?? this.grams,
      eatenAt: eatenAt ?? this.eatenAt,
      slot: slot ?? this.slot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (energyKcal.present) {
      map['energy_kcal'] = Variable<double>(energyKcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbohydrateG.present) {
      map['carbohydrate_g'] = Variable<double>(carbohydrateG.value);
    }
    if (sugarG.present) {
      map['sugar_g'] = Variable<double>(sugarG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (saturatedFatG.present) {
      map['saturated_fat_g'] = Variable<double>(saturatedFatG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (cholesterolMg.present) {
      map['cholesterol_mg'] = Variable<double>(cholesterolMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (phosphorusMg.present) {
      map['phosphorus_mg'] = Variable<double>(phosphorusMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (zincMg.present) {
      map['zinc_mg'] = Variable<double>(zincMg.value);
    }
    if (copperMg.present) {
      map['copper_mg'] = Variable<double>(copperMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (thiaminMg.present) {
      map['thiamin_mg'] = Variable<double>(thiaminMg.value);
    }
    if (riboflavinMg.present) {
      map['riboflavin_mg'] = Variable<double>(riboflavinMg.value);
    }
    if (niacinMg.present) {
      map['niacin_mg'] = Variable<double>(niacinMg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (foodName.present) {
      map['food_name'] = Variable<String>(foodName.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(
        $FoodLogEntriesTable.$convertersource.toSql(source.value),
      );
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (eatenAt.present) {
      map['eaten_at'] = Variable<DateTime>(eatenAt.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodLogEntriesCompanion(')
          ..write('energyKcal: $energyKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbohydrateG: $carbohydrateG, ')
          ..write('sugarG: $sugarG, ')
          ..write('fiberG: $fiberG, ')
          ..write('fatG: $fatG, ')
          ..write('saturatedFatG: $saturatedFatG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('cholesterolMg: $cholesterolMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('phosphorusMg: $phosphorusMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('zincMg: $zincMg, ')
          ..write('copperMg: $copperMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('thiaminMg: $thiaminMg, ')
          ..write('riboflavinMg: $riboflavinMg, ')
          ..write('niacinMg: $niacinMg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('foodName: $foodName, ')
          ..write('source: $source, ')
          ..write('grams: $grams, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<ExerciseType>($ExercisesTable.$convertertype);
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  primaryMuscles = GeneratedColumn<String>(
    'primary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$converterprimaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  secondaryMuscles = GeneratedColumn<String>(
    'secondary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$convertersecondaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ExercisesTable.$converterinstructions);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> images =
      GeneratedColumn<String>(
        'images',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ExercisesTable.$converterimages);
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metMeta = const VerificationMeta('met');
  @override
  late final GeneratedColumn<double> met = GeneratedColumn<double>(
    'met',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    name,
    type,
    equipment,
    primaryMuscles,
    secondaryMuscles,
    instructions,
    images,
    restSeconds,
    met,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('met')) {
      context.handle(
        _metMeta,
        met.isAcceptableOrUnknown(data['met']!, _metMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $ExercisesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      ),
      primaryMuscles: $ExercisesTable.$converterprimaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primary_muscles'],
        )!,
      ),
      secondaryMuscles: $ExercisesTable.$convertersecondaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}secondary_muscles'],
        )!,
      ),
      instructions: $ExercisesTable.$converterinstructions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}instructions'],
        )!,
      ),
      images: $ExercisesTable.$converterimages.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}images'],
        )!,
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      met: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}met'],
      ),
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExerciseType, int, int> $convertertype =
      const EnumIndexConverter<ExerciseType>(ExerciseType.values);
  static TypeConverter<List<String>, String> $converterprimaryMuscles =
      const StringList();
  static TypeConverter<List<String>, String> $convertersecondaryMuscles =
      const StringList();
  static TypeConverter<List<String>, String> $converterinstructions =
      const StringList();
  static TypeConverter<List<String>, String> $converterimages =
      const StringList();
}

class Exercise extends DataClass implements Insertable<Exercise> {
  final int id;
  final String? sourceId;
  final String name;
  final ExerciseType type;
  final String? equipment;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;

  /// Asset paths, in order.
  final List<String> images;

  /// Remembered rest time. 0 is off; null uses the default rest time.
  final int? restSeconds;

  /// MET for the Calories Burnt estimate. Null uses the strength MET.
  final double? met;
  const Exercise({
    required this.id,
    this.sourceId,
    required this.name,
    required this.type,
    this.equipment,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.instructions,
    required this.images,
    this.restSeconds,
    this.met,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<int>($ExercisesTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles),
      );
    }
    {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(secondaryMuscles),
      );
    }
    {
      map['instructions'] = Variable<String>(
        $ExercisesTable.$converterinstructions.toSql(instructions),
      );
    }
    {
      map['images'] = Variable<String>(
        $ExercisesTable.$converterimages.toSql(images),
      );
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    if (!nullToAbsent || met != null) {
      map['met'] = Variable<double>(met);
    }
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      id: Value(id),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      name: Value(name),
      type: Value(type),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      primaryMuscles: Value(primaryMuscles),
      secondaryMuscles: Value(secondaryMuscles),
      instructions: Value(instructions),
      images: Value(images),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      met: met == null && nullToAbsent ? const Value.absent() : Value(met),
    );
  }

  factory Exercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exercise(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      name: serializer.fromJson<String>(json['name']),
      type: $ExercisesTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      equipment: serializer.fromJson<String?>(json['equipment']),
      primaryMuscles: serializer.fromJson<List<String>>(json['primaryMuscles']),
      secondaryMuscles: serializer.fromJson<List<String>>(
        json['secondaryMuscles'],
      ),
      instructions: serializer.fromJson<List<String>>(json['instructions']),
      images: serializer.fromJson<List<String>>(json['images']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      met: serializer.fromJson<double?>(json['met']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String?>(sourceId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<int>(
        $ExercisesTable.$convertertype.toJson(type),
      ),
      'equipment': serializer.toJson<String?>(equipment),
      'primaryMuscles': serializer.toJson<List<String>>(primaryMuscles),
      'secondaryMuscles': serializer.toJson<List<String>>(secondaryMuscles),
      'instructions': serializer.toJson<List<String>>(instructions),
      'images': serializer.toJson<List<String>>(images),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'met': serializer.toJson<double?>(met),
    };
  }

  Exercise copyWith({
    int? id,
    Value<String?> sourceId = const Value.absent(),
    String? name,
    ExerciseType? type,
    Value<String?> equipment = const Value.absent(),
    List<String>? primaryMuscles,
    List<String>? secondaryMuscles,
    List<String>? instructions,
    List<String>? images,
    Value<int?> restSeconds = const Value.absent(),
    Value<double?> met = const Value.absent(),
  }) => Exercise(
    id: id ?? this.id,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    name: name ?? this.name,
    type: type ?? this.type,
    equipment: equipment.present ? equipment.value : this.equipment,
    primaryMuscles: primaryMuscles ?? this.primaryMuscles,
    secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
    instructions: instructions ?? this.instructions,
    images: images ?? this.images,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    met: met.present ? met.value : this.met,
  );
  Exercise copyWithCompanion(ExercisesCompanion data) {
    return Exercise(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      primaryMuscles: data.primaryMuscles.present
          ? data.primaryMuscles.value
          : this.primaryMuscles,
      secondaryMuscles: data.secondaryMuscles.present
          ? data.secondaryMuscles.value
          : this.secondaryMuscles,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      images: data.images.present ? data.images.value : this.images,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      met: data.met.present ? data.met.value : this.met,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exercise(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('equipment: $equipment, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('instructions: $instructions, ')
          ..write('images: $images, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('met: $met')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    name,
    type,
    equipment,
    primaryMuscles,
    secondaryMuscles,
    instructions,
    images,
    restSeconds,
    met,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exercise &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.name == this.name &&
          other.type == this.type &&
          other.equipment == this.equipment &&
          other.primaryMuscles == this.primaryMuscles &&
          other.secondaryMuscles == this.secondaryMuscles &&
          other.instructions == this.instructions &&
          other.images == this.images &&
          other.restSeconds == this.restSeconds &&
          other.met == this.met);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<int> id;
  final Value<String?> sourceId;
  final Value<String> name;
  final Value<ExerciseType> type;
  final Value<String?> equipment;
  final Value<List<String>> primaryMuscles;
  final Value<List<String>> secondaryMuscles;
  final Value<List<String>> instructions;
  final Value<List<String>> images;
  final Value<int?> restSeconds;
  final Value<double?> met;
  const ExercisesCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.equipment = const Value.absent(),
    this.primaryMuscles = const Value.absent(),
    this.secondaryMuscles = const Value.absent(),
    this.instructions = const Value.absent(),
    this.images = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.met = const Value.absent(),
  });
  ExercisesCompanion.insert({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    required String name,
    required ExerciseType type,
    this.equipment = const Value.absent(),
    required List<String> primaryMuscles,
    required List<String> secondaryMuscles,
    required List<String> instructions,
    required List<String> images,
    this.restSeconds = const Value.absent(),
    this.met = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       primaryMuscles = Value(primaryMuscles),
       secondaryMuscles = Value(secondaryMuscles),
       instructions = Value(instructions),
       images = Value(images);
  static Insertable<Exercise> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<String>? name,
    Expression<int>? type,
    Expression<String>? equipment,
    Expression<String>? primaryMuscles,
    Expression<String>? secondaryMuscles,
    Expression<String>? instructions,
    Expression<String>? images,
    Expression<int>? restSeconds,
    Expression<double>? met,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (equipment != null) 'equipment': equipment,
      if (primaryMuscles != null) 'primary_muscles': primaryMuscles,
      if (secondaryMuscles != null) 'secondary_muscles': secondaryMuscles,
      if (instructions != null) 'instructions': instructions,
      if (images != null) 'images': images,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (met != null) 'met': met,
    });
  }

  ExercisesCompanion copyWith({
    Value<int>? id,
    Value<String?>? sourceId,
    Value<String>? name,
    Value<ExerciseType>? type,
    Value<String?>? equipment,
    Value<List<String>>? primaryMuscles,
    Value<List<String>>? secondaryMuscles,
    Value<List<String>>? instructions,
    Value<List<String>>? images,
    Value<int?>? restSeconds,
    Value<double?>? met,
  }) {
    return ExercisesCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      name: name ?? this.name,
      type: type ?? this.type,
      equipment: equipment ?? this.equipment,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      instructions: instructions ?? this.instructions,
      images: images ?? this.images,
      restSeconds: restSeconds ?? this.restSeconds,
      met: met ?? this.met,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $ExercisesTable.$convertertype.toSql(type.value),
      );
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (primaryMuscles.present) {
      map['primary_muscles'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscles.toSql(primaryMuscles.value),
      );
    }
    if (secondaryMuscles.present) {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(
          secondaryMuscles.value,
        ),
      );
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(
        $ExercisesTable.$converterinstructions.toSql(instructions.value),
      );
    }
    if (images.present) {
      map['images'] = Variable<String>(
        $ExercisesTable.$converterimages.toSql(images.value),
      );
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (met.present) {
      map['met'] = Variable<double>(met.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('equipment: $equipment, ')
          ..write('primaryMuscles: $primaryMuscles, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('instructions: $instructions, ')
          ..write('images: $images, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('met: $met')
          ..write(')'))
        .toString();
  }
}

class $ServingsTable extends Servings
    with TableInfo<$ServingsTable, ServingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weighedMeta = const VerificationMeta(
    'weighed',
  );
  @override
  late final GeneratedColumn<bool> weighed = GeneratedColumn<bool>(
    'weighed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weighed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, foodId, name, grams, weighed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('weighed')) {
      context.handle(
        _weighedMeta,
        weighed.isAcceptableOrUnknown(data['weighed']!, _weighedMeta),
      );
    } else if (isInserting) {
      context.missing(_weighedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      weighed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weighed'],
      )!,
    );
  }

  @override
  $ServingsTable createAlias(String alias) {
    return $ServingsTable(attachedDatabase, alias);
  }
}

class ServingRow extends DataClass implements Insertable<ServingRow> {
  final int id;
  final int foodId;
  final String name;
  final double grams;
  final bool weighed;
  const ServingRow({
    required this.id,
    required this.foodId,
    required this.name,
    required this.grams,
    required this.weighed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['food_id'] = Variable<int>(foodId);
    map['name'] = Variable<String>(name);
    map['grams'] = Variable<double>(grams);
    map['weighed'] = Variable<bool>(weighed);
    return map;
  }

  ServingsCompanion toCompanion(bool nullToAbsent) {
    return ServingsCompanion(
      id: Value(id),
      foodId: Value(foodId),
      name: Value(name),
      grams: Value(grams),
      weighed: Value(weighed),
    );
  }

  factory ServingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServingRow(
      id: serializer.fromJson<int>(json['id']),
      foodId: serializer.fromJson<int>(json['foodId']),
      name: serializer.fromJson<String>(json['name']),
      grams: serializer.fromJson<double>(json['grams']),
      weighed: serializer.fromJson<bool>(json['weighed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'foodId': serializer.toJson<int>(foodId),
      'name': serializer.toJson<String>(name),
      'grams': serializer.toJson<double>(grams),
      'weighed': serializer.toJson<bool>(weighed),
    };
  }

  ServingRow copyWith({
    int? id,
    int? foodId,
    String? name,
    double? grams,
    bool? weighed,
  }) => ServingRow(
    id: id ?? this.id,
    foodId: foodId ?? this.foodId,
    name: name ?? this.name,
    grams: grams ?? this.grams,
    weighed: weighed ?? this.weighed,
  );
  ServingRow copyWithCompanion(ServingsCompanion data) {
    return ServingRow(
      id: data.id.present ? data.id.value : this.id,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
      weighed: data.weighed.present ? data.weighed.value : this.weighed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServingRow(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('weighed: $weighed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, foodId, name, grams, weighed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServingRow &&
          other.id == this.id &&
          other.foodId == this.foodId &&
          other.name == this.name &&
          other.grams == this.grams &&
          other.weighed == this.weighed);
}

class ServingsCompanion extends UpdateCompanion<ServingRow> {
  final Value<int> id;
  final Value<int> foodId;
  final Value<String> name;
  final Value<double> grams;
  final Value<bool> weighed;
  const ServingsCompanion({
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    this.weighed = const Value.absent(),
  });
  ServingsCompanion.insert({
    this.id = const Value.absent(),
    required int foodId,
    required String name,
    required double grams,
    required bool weighed,
  }) : foodId = Value(foodId),
       name = Value(name),
       grams = Value(grams),
       weighed = Value(weighed);
  static Insertable<ServingRow> custom({
    Expression<int>? id,
    Expression<int>? foodId,
    Expression<String>? name,
    Expression<double>? grams,
    Expression<bool>? weighed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (foodId != null) 'food_id': foodId,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
      if (weighed != null) 'weighed': weighed,
    });
  }

  ServingsCompanion copyWith({
    Value<int>? id,
    Value<int>? foodId,
    Value<String>? name,
    Value<double>? grams,
    Value<bool>? weighed,
  }) {
    return ServingsCompanion(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      weighed: weighed ?? this.weighed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (weighed.present) {
      map['weighed'] = Variable<bool>(weighed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServingsCompanion(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('weighed: $weighed')
          ..write(')'))
        .toString();
  }
}

class $EntryServingsTable extends EntryServings
    with TableInfo<$EntryServingsTable, EntryServingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntryServingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES food_log_entries (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<double> count = GeneratedColumn<double>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weighedMeta = const VerificationMeta(
    'weighed',
  );
  @override
  late final GeneratedColumn<bool> weighed = GeneratedColumn<bool>(
    'weighed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weighed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [entryId, name, count, weighed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entry_servings';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryServingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('weighed')) {
      context.handle(
        _weighedMeta,
        weighed.isAcceptableOrUnknown(data['weighed']!, _weighedMeta),
      );
    } else if (isInserting) {
      context.missing(_weighedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  EntryServingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryServingRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}count'],
      )!,
      weighed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weighed'],
      )!,
    );
  }

  @override
  $EntryServingsTable createAlias(String alias) {
    return $EntryServingsTable(attachedDatabase, alias);
  }
}

class EntryServingRow extends DataClass implements Insertable<EntryServingRow> {
  final int entryId;
  final String name;
  final double count;
  final bool weighed;
  const EntryServingRow({
    required this.entryId,
    required this.name,
    required this.count,
    required this.weighed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['name'] = Variable<String>(name);
    map['count'] = Variable<double>(count);
    map['weighed'] = Variable<bool>(weighed);
    return map;
  }

  EntryServingsCompanion toCompanion(bool nullToAbsent) {
    return EntryServingsCompanion(
      entryId: Value(entryId),
      name: Value(name),
      count: Value(count),
      weighed: Value(weighed),
    );
  }

  factory EntryServingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryServingRow(
      entryId: serializer.fromJson<int>(json['entryId']),
      name: serializer.fromJson<String>(json['name']),
      count: serializer.fromJson<double>(json['count']),
      weighed: serializer.fromJson<bool>(json['weighed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'name': serializer.toJson<String>(name),
      'count': serializer.toJson<double>(count),
      'weighed': serializer.toJson<bool>(weighed),
    };
  }

  EntryServingRow copyWith({
    int? entryId,
    String? name,
    double? count,
    bool? weighed,
  }) => EntryServingRow(
    entryId: entryId ?? this.entryId,
    name: name ?? this.name,
    count: count ?? this.count,
    weighed: weighed ?? this.weighed,
  );
  EntryServingRow copyWithCompanion(EntryServingsCompanion data) {
    return EntryServingRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      name: data.name.present ? data.name.value : this.name,
      count: data.count.present ? data.count.value : this.count,
      weighed: data.weighed.present ? data.weighed.value : this.weighed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryServingRow(')
          ..write('entryId: $entryId, ')
          ..write('name: $name, ')
          ..write('count: $count, ')
          ..write('weighed: $weighed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, name, count, weighed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryServingRow &&
          other.entryId == this.entryId &&
          other.name == this.name &&
          other.count == this.count &&
          other.weighed == this.weighed);
}

class EntryServingsCompanion extends UpdateCompanion<EntryServingRow> {
  final Value<int> entryId;
  final Value<String> name;
  final Value<double> count;
  final Value<bool> weighed;
  const EntryServingsCompanion({
    this.entryId = const Value.absent(),
    this.name = const Value.absent(),
    this.count = const Value.absent(),
    this.weighed = const Value.absent(),
  });
  EntryServingsCompanion.insert({
    this.entryId = const Value.absent(),
    required String name,
    required double count,
    required bool weighed,
  }) : name = Value(name),
       count = Value(count),
       weighed = Value(weighed);
  static Insertable<EntryServingRow> custom({
    Expression<int>? entryId,
    Expression<String>? name,
    Expression<double>? count,
    Expression<bool>? weighed,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (name != null) 'name': name,
      if (count != null) 'count': count,
      if (weighed != null) 'weighed': weighed,
    });
  }

  EntryServingsCompanion copyWith({
    Value<int>? entryId,
    Value<String>? name,
    Value<double>? count,
    Value<bool>? weighed,
  }) {
    return EntryServingsCompanion(
      entryId: entryId ?? this.entryId,
      name: name ?? this.name,
      count: count ?? this.count,
      weighed: weighed ?? this.weighed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (count.present) {
      map['count'] = Variable<double>(count.value);
    }
    if (weighed.present) {
      map['weighed'] = Variable<bool>(weighed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntryServingsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('name: $name, ')
          ..write('count: $count, ')
          ..write('weighed: $weighed')
          ..write(')'))
        .toString();
  }
}

class $TargetOverridesTable extends TargetOverrides
    with TableInfo<$TargetOverridesTable, TargetOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
    'protein_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<int> fatG = GeneratedColumn<int>(
    'fat_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<int> carbsG = GeneratedColumn<int>(
    'carbs_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kcal, proteinG, fatG, carbsG];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'target_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<TargetOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TargetOverrideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TargetOverrideRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_g'],
      ),
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_g'],
      ),
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbs_g'],
      ),
    );
  }

  @override
  $TargetOverridesTable createAlias(String alias) {
    return $TargetOverridesTable(attachedDatabase, alias);
  }
}

class TargetOverrideRow extends DataClass
    implements Insertable<TargetOverrideRow> {
  final int id;
  final int? kcal;
  final int? proteinG;
  final int? fatG;
  final int? carbsG;
  const TargetOverrideRow({
    required this.id,
    this.kcal,
    this.proteinG,
    this.fatG,
    this.carbsG,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<int>(proteinG);
    }
    if (!nullToAbsent || fatG != null) {
      map['fat_g'] = Variable<int>(fatG);
    }
    if (!nullToAbsent || carbsG != null) {
      map['carbs_g'] = Variable<int>(carbsG);
    }
    return map;
  }

  TargetOverridesCompanion toCompanion(bool nullToAbsent) {
    return TargetOverridesCompanion(
      id: Value(id),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      fatG: fatG == null && nullToAbsent ? const Value.absent() : Value(fatG),
      carbsG: carbsG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsG),
    );
  }

  factory TargetOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TargetOverrideRow(
      id: serializer.fromJson<int>(json['id']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      proteinG: serializer.fromJson<int?>(json['proteinG']),
      fatG: serializer.fromJson<int?>(json['fatG']),
      carbsG: serializer.fromJson<int?>(json['carbsG']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kcal': serializer.toJson<int?>(kcal),
      'proteinG': serializer.toJson<int?>(proteinG),
      'fatG': serializer.toJson<int?>(fatG),
      'carbsG': serializer.toJson<int?>(carbsG),
    };
  }

  TargetOverrideRow copyWith({
    int? id,
    Value<int?> kcal = const Value.absent(),
    Value<int?> proteinG = const Value.absent(),
    Value<int?> fatG = const Value.absent(),
    Value<int?> carbsG = const Value.absent(),
  }) => TargetOverrideRow(
    id: id ?? this.id,
    kcal: kcal.present ? kcal.value : this.kcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    fatG: fatG.present ? fatG.value : this.fatG,
    carbsG: carbsG.present ? carbsG.value : this.carbsG,
  );
  TargetOverrideRow copyWithCompanion(TargetOverridesCompanion data) {
    return TargetOverrideRow(
      id: data.id.present ? data.id.value : this.id,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TargetOverrideRow(')
          ..write('id: $id, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('fatG: $fatG, ')
          ..write('carbsG: $carbsG')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kcal, proteinG, fatG, carbsG);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TargetOverrideRow &&
          other.id == this.id &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.fatG == this.fatG &&
          other.carbsG == this.carbsG);
}

class TargetOverridesCompanion extends UpdateCompanion<TargetOverrideRow> {
  final Value<int> id;
  final Value<int?> kcal;
  final Value<int?> proteinG;
  final Value<int?> fatG;
  final Value<int?> carbsG;
  const TargetOverridesCompanion({
    this.id = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.carbsG = const Value.absent(),
  });
  TargetOverridesCompanion.insert({
    this.id = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.carbsG = const Value.absent(),
  });
  static Insertable<TargetOverrideRow> custom({
    Expression<int>? id,
    Expression<int>? kcal,
    Expression<int>? proteinG,
    Expression<int>? fatG,
    Expression<int>? carbsG,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (fatG != null) 'fat_g': fatG,
      if (carbsG != null) 'carbs_g': carbsG,
    });
  }

  TargetOverridesCompanion copyWith({
    Value<int>? id,
    Value<int?>? kcal,
    Value<int?>? proteinG,
    Value<int?>? fatG,
    Value<int?>? carbsG,
  }) {
    return TargetOverridesCompanion(
      id: id ?? this.id,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      fatG: fatG ?? this.fatG,
      carbsG: carbsG ?? this.carbsG,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<int>(fatG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<int>(carbsG.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetOverridesCompanion(')
          ..write('id: $id, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('fatG: $fatG, ')
          ..write('carbsG: $carbsG')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts
    with TableInfo<$WorkoutsTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesBurntOverrideMeta =
      const VerificationMeta('caloriesBurntOverride');
  @override
  late final GeneratedColumn<double> caloriesBurntOverride =
      GeneratedColumn<double>(
        'calories_burnt_override',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    durationSeconds,
    caloriesBurntOverride,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('calories_burnt_override')) {
      context.handle(
        _caloriesBurntOverrideMeta,
        caloriesBurntOverride.isAcceptableOrUnknown(
          data['calories_burnt_override']!,
          _caloriesBurntOverrideMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      caloriesBurntOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_burnt_override'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final int id;
  final DateTime startedAt;
  final int? durationSeconds;

  /// Typed Calories Burnt (kcal). Null means the app estimates it.
  final double? caloriesBurntOverride;

  /// Null (old Workouts) shows as "Workout".
  final String? name;
  const WorkoutRow({
    required this.id,
    required this.startedAt,
    this.durationSeconds,
    this.caloriesBurntOverride,
    this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || caloriesBurntOverride != null) {
      map['calories_burnt_override'] = Variable<double>(caloriesBurntOverride);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    return map;
  }

  WorkoutsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      caloriesBurntOverride: caloriesBurntOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(caloriesBurntOverride),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      caloriesBurntOverride: serializer.fromJson<double?>(
        json['caloriesBurntOverride'],
      ),
      name: serializer.fromJson<String?>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'caloriesBurntOverride': serializer.toJson<double?>(
        caloriesBurntOverride,
      ),
      'name': serializer.toJson<String?>(name),
    };
  }

  WorkoutRow copyWith({
    int? id,
    DateTime? startedAt,
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> caloriesBurntOverride = const Value.absent(),
    Value<String?> name = const Value.absent(),
  }) => WorkoutRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    caloriesBurntOverride: caloriesBurntOverride.present
        ? caloriesBurntOverride.value
        : this.caloriesBurntOverride,
    name: name.present ? name.value : this.name,
  );
  WorkoutRow copyWithCompanion(WorkoutsCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      caloriesBurntOverride: data.caloriesBurntOverride.present
          ? data.caloriesBurntOverride.value
          : this.caloriesBurntOverride,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('caloriesBurntOverride: $caloriesBurntOverride, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startedAt, durationSeconds, caloriesBurntOverride, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.caloriesBurntOverride == this.caloriesBurntOverride &&
          other.name == this.name);
}

class WorkoutsCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<int?> durationSeconds;
  final Value<double?> caloriesBurntOverride;
  final Value<String?> name;
  const WorkoutsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.caloriesBurntOverride = const Value.absent(),
    this.name = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    this.durationSeconds = const Value.absent(),
    this.caloriesBurntOverride = const Value.absent(),
    this.name = const Value.absent(),
  }) : startedAt = Value(startedAt);
  static Insertable<WorkoutRow> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<int>? durationSeconds,
    Expression<double>? caloriesBurntOverride,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (caloriesBurntOverride != null)
        'calories_burnt_override': caloriesBurntOverride,
      if (name != null) 'name': name,
    });
  }

  WorkoutsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<int?>? durationSeconds,
    Value<double?>? caloriesBurntOverride,
    Value<String?>? name,
  }) {
    return WorkoutsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      caloriesBurntOverride:
          caloriesBurntOverride ?? this.caloriesBurntOverride,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (caloriesBurntOverride.present) {
      map['calories_burnt_override'] = Variable<double>(
        caloriesBurntOverride.value,
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('caloriesBurntOverride: $caloriesBurntOverride, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supersetGroupMeta = const VerificationMeta(
    'supersetGroup',
  );
  @override
  late final GeneratedColumn<int> supersetGroup = GeneratedColumn<int>(
    'superset_group',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    exerciseId,
    position,
    supersetGroup,
    note,
    restSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('superset_group')) {
      context.handle(
        _supersetGroupMeta,
        supersetGroup.isAcceptableOrUnknown(
          data['superset_group']!,
          _supersetGroupMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      supersetGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}superset_group'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutExerciseRow extends DataClass
    implements Insertable<WorkoutExerciseRow> {
  final int id;
  final int workoutId;
  final int exerciseId;
  final int position;

  /// Exercises of one Workout with the same number are one Superset. Null: not in a Superset.
  final int? supersetGroup;
  final String? note;

  /// Rest time for this Workout only; 0 is off; null uses the rest time of the Exercise.
  final int? restSeconds;
  const WorkoutExerciseRow({
    required this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.position,
    this.supersetGroup,
    this.note,
    this.restSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_id'] = Variable<int>(workoutId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || supersetGroup != null) {
      map['superset_group'] = Variable<int>(supersetGroup);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      exerciseId: Value(exerciseId),
      position: Value(position),
      supersetGroup: supersetGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(supersetGroup),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
    );
  }

  factory WorkoutExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
      supersetGroup: serializer.fromJson<int?>(json['supersetGroup']),
      note: serializer.fromJson<String?>(json['note']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutId': serializer.toJson<int>(workoutId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'position': serializer.toJson<int>(position),
      'supersetGroup': serializer.toJson<int?>(supersetGroup),
      'note': serializer.toJson<String?>(note),
      'restSeconds': serializer.toJson<int?>(restSeconds),
    };
  }

  WorkoutExerciseRow copyWith({
    int? id,
    int? workoutId,
    int? exerciseId,
    int? position,
    Value<int?> supersetGroup = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> restSeconds = const Value.absent(),
  }) => WorkoutExerciseRow(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
    supersetGroup: supersetGroup.present
        ? supersetGroup.value
        : this.supersetGroup,
    note: note.present ? note.value : this.note,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
  );
  WorkoutExerciseRow copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
      supersetGroup: data.supersetGroup.present
          ? data.supersetGroup.value
          : this.supersetGroup,
      note: data.note.present ? data.note.value : this.note,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('supersetGroup: $supersetGroup, ')
          ..write('note: $note, ')
          ..write('restSeconds: $restSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    exerciseId,
    position,
    supersetGroup,
    note,
    restSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExerciseRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position &&
          other.supersetGroup == this.supersetGroup &&
          other.note == this.note &&
          other.restSeconds == this.restSeconds);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExerciseRow> {
  final Value<int> id;
  final Value<int> workoutId;
  final Value<int> exerciseId;
  final Value<int> position;
  final Value<int?> supersetGroup;
  final Value<String?> note;
  final Value<int?> restSeconds;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.supersetGroup = const Value.absent(),
    this.note = const Value.absent(),
    this.restSeconds = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int workoutId,
    required int exerciseId,
    required int position,
    this.supersetGroup = const Value.absent(),
    this.note = const Value.absent(),
    this.restSeconds = const Value.absent(),
  }) : workoutId = Value(workoutId),
       exerciseId = Value(exerciseId),
       position = Value(position);
  static Insertable<WorkoutExerciseRow> custom({
    Expression<int>? id,
    Expression<int>? workoutId,
    Expression<int>? exerciseId,
    Expression<int>? position,
    Expression<int>? supersetGroup,
    Expression<String>? note,
    Expression<int>? restSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (supersetGroup != null) 'superset_group': supersetGroup,
      if (note != null) 'note': note,
      if (restSeconds != null) 'rest_seconds': restSeconds,
    });
  }

  WorkoutExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutId,
    Value<int>? exerciseId,
    Value<int>? position,
    Value<int?>? supersetGroup,
    Value<String?>? note,
    Value<int?>? restSeconds,
  }) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      supersetGroup: supersetGroup ?? this.supersetGroup,
      note: note ?? this.note,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (supersetGroup.present) {
      map['superset_group'] = Variable<int>(supersetGroup.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('supersetGroup: $supersetGroup, ')
          ..write('note: $note, ')
          ..write('restSeconds: $restSeconds')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<int> workoutExerciseId = GeneratedColumn<int>(
    'workout_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_exercises (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SetType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SetType>($WorkoutSetsTable.$convertertype);
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMinRepsMeta = const VerificationMeta(
    'targetMinReps',
  );
  @override
  late final GeneratedColumn<int> targetMinReps = GeneratedColumn<int>(
    'target_min_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMaxRepsMeta = const VerificationMeta(
    'targetMaxReps',
  );
  @override
  late final GeneratedColumn<int> targetMaxReps = GeneratedColumn<int>(
    'target_max_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutExerciseId,
    type,
    weightKg,
    reps,
    durationSeconds,
    distanceKm,
    targetMinReps,
    targetMaxReps,
    done,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    if (data.containsKey('target_min_reps')) {
      context.handle(
        _targetMinRepsMeta,
        targetMinReps.isAcceptableOrUnknown(
          data['target_min_reps']!,
          _targetMinRepsMeta,
        ),
      );
    }
    if (data.containsKey('target_max_reps')) {
      context.handle(
        _targetMaxRepsMeta,
        targetMaxReps.isAcceptableOrUnknown(
          data['target_max_reps']!,
          _targetMaxRepsMeta,
        ),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      type: $WorkoutSetsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      ),
      targetMinReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_min_reps'],
      ),
      targetMaxReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_max_reps'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SetType, int, int> $convertertype =
      const EnumIndexConverter<SetType>(SetType.values);
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final int id;
  final int workoutExerciseId;
  final SetType type;
  final double? weightKg;
  final int? reps;
  final int? durationSeconds;
  final double? distanceKm;

  /// The Rep Range of the Routine, shown as a hint while [reps] is empty. Null for a fixed number.
  final int? targetMinReps;
  final int? targetMaxReps;
  final bool done;
  const WorkoutSet({
    required this.id,
    required this.workoutExerciseId,
    required this.type,
    this.weightKg,
    this.reps,
    this.durationSeconds,
    this.distanceKm,
    this.targetMinReps,
    this.targetMaxReps,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_exercise_id'] = Variable<int>(workoutExerciseId);
    {
      map['type'] = Variable<int>($WorkoutSetsTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    if (!nullToAbsent || targetMinReps != null) {
      map['target_min_reps'] = Variable<int>(targetMinReps);
    }
    if (!nullToAbsent || targetMaxReps != null) {
      map['target_max_reps'] = Variable<int>(targetMaxReps);
    }
    map['done'] = Variable<bool>(done);
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      id: Value(id),
      workoutExerciseId: Value(workoutExerciseId),
      type: Value(type),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
      targetMinReps: targetMinReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMinReps),
      targetMaxReps: targetMaxReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMaxReps),
      done: Value(done),
    );
  }

  factory WorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      id: serializer.fromJson<int>(json['id']),
      workoutExerciseId: serializer.fromJson<int>(json['workoutExerciseId']),
      type: $WorkoutSetsTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int?>(json['reps']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
      targetMinReps: serializer.fromJson<int?>(json['targetMinReps']),
      targetMaxReps: serializer.fromJson<int?>(json['targetMaxReps']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutExerciseId': serializer.toJson<int>(workoutExerciseId),
      'type': serializer.toJson<int>(
        $WorkoutSetsTable.$convertertype.toJson(type),
      ),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int?>(reps),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'distanceKm': serializer.toJson<double?>(distanceKm),
      'targetMinReps': serializer.toJson<int?>(targetMinReps),
      'targetMaxReps': serializer.toJson<int?>(targetMaxReps),
      'done': serializer.toJson<bool>(done),
    };
  }

  WorkoutSet copyWith({
    int? id,
    int? workoutExerciseId,
    SetType? type,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> distanceKm = const Value.absent(),
    Value<int?> targetMinReps = const Value.absent(),
    Value<int?> targetMaxReps = const Value.absent(),
    bool? done,
  }) => WorkoutSet(
    id: id ?? this.id,
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    type: type ?? this.type,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps.present ? reps.value : this.reps,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
    targetMinReps: targetMinReps.present
        ? targetMinReps.value
        : this.targetMinReps,
    targetMaxReps: targetMaxReps.present
        ? targetMaxReps.value
        : this.targetMaxReps,
    done: done ?? this.done,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      type: data.type.present ? data.type.value : this.type,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      targetMinReps: data.targetMinReps.present
          ? data.targetMinReps.value
          : this.targetMinReps,
      targetMaxReps: data.targetMaxReps.present
          ? data.targetMaxReps.value
          : this.targetMaxReps,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('type: $type, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('targetMinReps: $targetMinReps, ')
          ..write('targetMaxReps: $targetMaxReps, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutExerciseId,
    type,
    weightKg,
    reps,
    durationSeconds,
    distanceKm,
    targetMinReps,
    targetMaxReps,
    done,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.id == this.id &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.type == this.type &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceKm == this.distanceKm &&
          other.targetMinReps == this.targetMinReps &&
          other.targetMaxReps == this.targetMaxReps &&
          other.done == this.done);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<int> id;
  final Value<int> workoutExerciseId;
  final Value<SetType> type;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> durationSeconds;
  final Value<double?> distanceKm;
  final Value<int?> targetMinReps;
  final Value<int?> targetMaxReps;
  final Value<bool> done;
  const WorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.workoutExerciseId = const Value.absent(),
    this.type = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.targetMinReps = const Value.absent(),
    this.targetMaxReps = const Value.absent(),
    this.done = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    this.id = const Value.absent(),
    required int workoutExerciseId,
    required SetType type,
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.targetMinReps = const Value.absent(),
    this.targetMaxReps = const Value.absent(),
    this.done = const Value.absent(),
  }) : workoutExerciseId = Value(workoutExerciseId),
       type = Value(type);
  static Insertable<WorkoutSet> custom({
    Expression<int>? id,
    Expression<int>? workoutExerciseId,
    Expression<int>? type,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? durationSeconds,
    Expression<double>? distanceKm,
    Expression<int>? targetMinReps,
    Expression<int>? targetMaxReps,
    Expression<bool>? done,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (type != null) 'type': type,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (targetMinReps != null) 'target_min_reps': targetMinReps,
      if (targetMaxReps != null) 'target_max_reps': targetMaxReps,
      if (done != null) 'done': done,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutExerciseId,
    Value<SetType>? type,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? durationSeconds,
    Value<double?>? distanceKm,
    Value<int?>? targetMinReps,
    Value<int?>? targetMaxReps,
    Value<bool>? done,
  }) {
    return WorkoutSetsCompanion(
      id: id ?? this.id,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      type: type ?? this.type,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
      targetMinReps: targetMinReps ?? this.targetMinReps,
      targetMaxReps: targetMaxReps ?? this.targetMaxReps,
      done: done ?? this.done,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<int>(workoutExerciseId.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $WorkoutSetsTable.$convertertype.toSql(type.value),
      );
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (targetMinReps.present) {
      map['target_min_reps'] = Variable<int>(targetMinReps.value);
    }
    if (targetMaxReps.present) {
      map['target_max_reps'] = Variable<int>(targetMaxReps.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('type: $type, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('targetMinReps: $targetMinReps, ')
          ..write('targetMaxReps: $targetMaxReps, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }
}

class $SavedMealsTable extends SavedMeals
    with TableInfo<$SavedMealsTable, SavedMealRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMealRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMealRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMealRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SavedMealsTable createAlias(String alias) {
    return $SavedMealsTable(attachedDatabase, alias);
  }
}

class SavedMealRow extends DataClass implements Insertable<SavedMealRow> {
  final int id;
  final String name;
  const SavedMealRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  SavedMealsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealsCompanion(id: Value(id), name: Value(name));
  }

  factory SavedMealRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMealRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  SavedMealRow copyWith({int? id, String? name}) =>
      SavedMealRow(id: id ?? this.id, name: name ?? this.name);
  SavedMealRow copyWithCompanion(SavedMealsCompanion data) {
    return SavedMealRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMealRow && other.id == this.id && other.name == this.name);
}

class SavedMealsCompanion extends UpdateCompanion<SavedMealRow> {
  final Value<int> id;
  final Value<String> name;
  const SavedMealsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  SavedMealsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<SavedMealRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  SavedMealsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return SavedMealsCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $SavedMealItemsTable extends SavedMealItems
    with TableInfo<$SavedMealItemsTable, SavedMealItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mealIdMeta = const VerificationMeta('mealId');
  @override
  late final GeneratedColumn<int> mealId = GeneratedColumn<int>(
    'meal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_meals (id)',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, mealId, foodId, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meal_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMealItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meal_id')) {
      context.handle(
        _mealIdMeta,
        mealId.isAcceptableOrUnknown(data['meal_id']!, _mealIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mealIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMealItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMealItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mealId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meal_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $SavedMealItemsTable createAlias(String alias) {
    return $SavedMealItemsTable(attachedDatabase, alias);
  }
}

class SavedMealItemRow extends DataClass
    implements Insertable<SavedMealItemRow> {
  final int id;
  final int mealId;
  final int foodId;
  final double grams;
  const SavedMealItemRow({
    required this.id,
    required this.mealId,
    required this.foodId,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meal_id'] = Variable<int>(mealId);
    map['food_id'] = Variable<int>(foodId);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  SavedMealItemsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealItemsCompanion(
      id: Value(id),
      mealId: Value(mealId),
      foodId: Value(foodId),
      grams: Value(grams),
    );
  }

  factory SavedMealItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMealItemRow(
      id: serializer.fromJson<int>(json['id']),
      mealId: serializer.fromJson<int>(json['mealId']),
      foodId: serializer.fromJson<int>(json['foodId']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mealId': serializer.toJson<int>(mealId),
      'foodId': serializer.toJson<int>(foodId),
      'grams': serializer.toJson<double>(grams),
    };
  }

  SavedMealItemRow copyWith({
    int? id,
    int? mealId,
    int? foodId,
    double? grams,
  }) => SavedMealItemRow(
    id: id ?? this.id,
    mealId: mealId ?? this.mealId,
    foodId: foodId ?? this.foodId,
    grams: grams ?? this.grams,
  );
  SavedMealItemRow copyWithCompanion(SavedMealItemsCompanion data) {
    return SavedMealItemRow(
      id: data.id.present ? data.id.value : this.id,
      mealId: data.mealId.present ? data.mealId.value : this.mealId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItemRow(')
          ..write('id: $id, ')
          ..write('mealId: $mealId, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, mealId, foodId, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMealItemRow &&
          other.id == this.id &&
          other.mealId == this.mealId &&
          other.foodId == this.foodId &&
          other.grams == this.grams);
}

class SavedMealItemsCompanion extends UpdateCompanion<SavedMealItemRow> {
  final Value<int> id;
  final Value<int> mealId;
  final Value<int> foodId;
  final Value<double> grams;
  const SavedMealItemsCompanion({
    this.id = const Value.absent(),
    this.mealId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.grams = const Value.absent(),
  });
  SavedMealItemsCompanion.insert({
    this.id = const Value.absent(),
    required int mealId,
    required int foodId,
    required double grams,
  }) : mealId = Value(mealId),
       foodId = Value(foodId),
       grams = Value(grams);
  static Insertable<SavedMealItemRow> custom({
    Expression<int>? id,
    Expression<int>? mealId,
    Expression<int>? foodId,
    Expression<double>? grams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mealId != null) 'meal_id': mealId,
      if (foodId != null) 'food_id': foodId,
      if (grams != null) 'grams': grams,
    });
  }

  SavedMealItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? mealId,
    Value<int>? foodId,
    Value<double>? grams,
  }) {
    return SavedMealItemsCompanion(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      foodId: foodId ?? this.foodId,
      grams: grams ?? this.grams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mealId.present) {
      map['meal_id'] = Variable<int>(mealId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItemsCompanion(')
          ..write('id: $id, ')
          ..write('mealId: $mealId, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, RecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _cookedGramsMeta = const VerificationMeta(
    'cookedGrams',
  );
  @override
  late final GeneratedColumn<double> cookedGrams = GeneratedColumn<double>(
    'cooked_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [foodId, cookedGrams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('cooked_grams')) {
      context.handle(
        _cookedGramsMeta,
        cookedGrams.isAcceptableOrUnknown(
          data['cooked_grams']!,
          _cookedGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cookedGramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {foodId};
  @override
  RecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeRow(
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      cookedGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cooked_grams'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class RecipeRow extends DataClass implements Insertable<RecipeRow> {
  final int foodId;
  final double cookedGrams;
  const RecipeRow({required this.foodId, required this.cookedGrams});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['food_id'] = Variable<int>(foodId);
    map['cooked_grams'] = Variable<double>(cookedGrams);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      foodId: Value(foodId),
      cookedGrams: Value(cookedGrams),
    );
  }

  factory RecipeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeRow(
      foodId: serializer.fromJson<int>(json['foodId']),
      cookedGrams: serializer.fromJson<double>(json['cookedGrams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'foodId': serializer.toJson<int>(foodId),
      'cookedGrams': serializer.toJson<double>(cookedGrams),
    };
  }

  RecipeRow copyWith({int? foodId, double? cookedGrams}) => RecipeRow(
    foodId: foodId ?? this.foodId,
    cookedGrams: cookedGrams ?? this.cookedGrams,
  );
  RecipeRow copyWithCompanion(RecipesCompanion data) {
    return RecipeRow(
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      cookedGrams: data.cookedGrams.present
          ? data.cookedGrams.value
          : this.cookedGrams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeRow(')
          ..write('foodId: $foodId, ')
          ..write('cookedGrams: $cookedGrams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(foodId, cookedGrams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeRow &&
          other.foodId == this.foodId &&
          other.cookedGrams == this.cookedGrams);
}

class RecipesCompanion extends UpdateCompanion<RecipeRow> {
  final Value<int> foodId;
  final Value<double> cookedGrams;
  const RecipesCompanion({
    this.foodId = const Value.absent(),
    this.cookedGrams = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.foodId = const Value.absent(),
    required double cookedGrams,
  }) : cookedGrams = Value(cookedGrams);
  static Insertable<RecipeRow> custom({
    Expression<int>? foodId,
    Expression<double>? cookedGrams,
  }) {
    return RawValuesInsertable({
      if (foodId != null) 'food_id': foodId,
      if (cookedGrams != null) 'cooked_grams': cookedGrams,
    });
  }

  RecipesCompanion copyWith({Value<int>? foodId, Value<double>? cookedGrams}) {
    return RecipesCompanion(
      foodId: foodId ?? this.foodId,
      cookedGrams: cookedGrams ?? this.cookedGrams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (cookedGrams.present) {
      map['cooked_grams'] = Variable<double>(cookedGrams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('foodId: $foodId, ')
          ..write('cookedGrams: $cookedGrams')
          ..write(')'))
        .toString();
  }
}

class $RecipeIngredientsTable extends RecipeIngredients
    with TableInfo<$RecipeIngredientsTable, RecipeIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<int> ingredientId = GeneratedColumn<int>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, recipeId, ingredientId, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeIngredient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeIngredient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      )!,
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ingredient_id'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $RecipeIngredientsTable createAlias(String alias) {
    return $RecipeIngredientsTable(attachedDatabase, alias);
  }
}

class RecipeIngredient extends DataClass
    implements Insertable<RecipeIngredient> {
  final int id;
  final int recipeId;
  final int ingredientId;
  final double grams;
  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.ingredientId,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recipe_id'] = Variable<int>(recipeId);
    map['ingredient_id'] = Variable<int>(ingredientId);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  RecipeIngredientsCompanion toCompanion(bool nullToAbsent) {
    return RecipeIngredientsCompanion(
      id: Value(id),
      recipeId: Value(recipeId),
      ingredientId: Value(ingredientId),
      grams: Value(grams),
    );
  }

  factory RecipeIngredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeIngredient(
      id: serializer.fromJson<int>(json['id']),
      recipeId: serializer.fromJson<int>(json['recipeId']),
      ingredientId: serializer.fromJson<int>(json['ingredientId']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recipeId': serializer.toJson<int>(recipeId),
      'ingredientId': serializer.toJson<int>(ingredientId),
      'grams': serializer.toJson<double>(grams),
    };
  }

  RecipeIngredient copyWith({
    int? id,
    int? recipeId,
    int? ingredientId,
    double? grams,
  }) => RecipeIngredient(
    id: id ?? this.id,
    recipeId: recipeId ?? this.recipeId,
    ingredientId: ingredientId ?? this.ingredientId,
    grams: grams ?? this.grams,
  );
  RecipeIngredient copyWithCompanion(RecipeIngredientsCompanion data) {
    return RecipeIngredient(
      id: data.id.present ? data.id.value : this.id,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredient(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recipeId, ingredientId, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeIngredient &&
          other.id == this.id &&
          other.recipeId == this.recipeId &&
          other.ingredientId == this.ingredientId &&
          other.grams == this.grams);
}

class RecipeIngredientsCompanion extends UpdateCompanion<RecipeIngredient> {
  final Value<int> id;
  final Value<int> recipeId;
  final Value<int> ingredientId;
  final Value<double> grams;
  const RecipeIngredientsCompanion({
    this.id = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.grams = const Value.absent(),
  });
  RecipeIngredientsCompanion.insert({
    this.id = const Value.absent(),
    required int recipeId,
    required int ingredientId,
    required double grams,
  }) : recipeId = Value(recipeId),
       ingredientId = Value(ingredientId),
       grams = Value(grams);
  static Insertable<RecipeIngredient> custom({
    Expression<int>? id,
    Expression<int>? recipeId,
    Expression<int>? ingredientId,
    Expression<double>? grams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (grams != null) 'grams': grams,
    });
  }

  RecipeIngredientsCompanion copyWith({
    Value<int>? id,
    Value<int>? recipeId,
    Value<int>? ingredientId,
    Value<double>? grams,
  }) {
    return RecipeIngredientsCompanion(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      ingredientId: ingredientId ?? this.ingredientId,
      grams: grams ?? this.grams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<int>(ingredientId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dumbbell'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, position, icon];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final int id;
  final String name;
  final int position;

  /// The name of a [RoutineIcon]. Routines from before icons have the default.
  final String icon;
  const RoutineRow({
    required this.id,
    required this.name,
    required this.position,
    required this.icon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['icon'] = Variable<String>(icon);
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      icon: Value(icon),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      icon: serializer.fromJson<String>(json['icon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'icon': serializer.toJson<String>(icon),
    };
  }

  RoutineRow copyWith({int? id, String? name, int? position, String? icon}) =>
      RoutineRow(
        id: id ?? this.id,
        name: name ?? this.name,
        position: position ?? this.position,
        icon: icon ?? this.icon,
      );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      icon: data.icon.present ? data.icon.value : this.icon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, position, icon);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.icon == this.icon);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  final Value<String> icon;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.icon = const Value.absent(),
  });
  RoutinesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int position,
    this.icon = const Value.absent(),
  }) : name = Value(name),
       position = Value(position);
  static Insertable<RoutineRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<String>? icon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (icon != null) 'icon': icon,
    });
  }

  RoutinesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
    Value<String>? icon,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      icon: icon ?? this.icon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }
}

class $RoutineExercisesTable extends RoutineExercises
    with TableInfo<$RoutineExercisesTable, RoutineExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, routineId, exerciseId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $RoutineExercisesTable createAlias(String alias) {
    return $RoutineExercisesTable(attachedDatabase, alias);
  }
}

class RoutineExerciseRow extends DataClass
    implements Insertable<RoutineExerciseRow> {
  final int id;
  final int routineId;
  final int exerciseId;
  final int position;
  const RoutineExerciseRow({
    required this.id,
    required this.routineId,
    required this.exerciseId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['position'] = Variable<int>(position);
    return map;
  }

  RoutineExercisesCompanion toCompanion(bool nullToAbsent) {
    return RoutineExercisesCompanion(
      id: Value(id),
      routineId: Value(routineId),
      exerciseId: Value(exerciseId),
      position: Value(position),
    );
  }

  factory RoutineExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'position': serializer.toJson<int>(position),
    };
  }

  RoutineExerciseRow copyWith({
    int? id,
    int? routineId,
    int? exerciseId,
    int? position,
  }) => RoutineExerciseRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
  );
  RoutineExerciseRow copyWithCompanion(RoutineExercisesCompanion data) {
    return RoutineExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExerciseRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, exerciseId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineExerciseRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position);
}

class RoutineExercisesCompanion extends UpdateCompanion<RoutineExerciseRow> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<int> exerciseId;
  final Value<int> position;
  const RoutineExercisesCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
  });
  RoutineExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required int exerciseId,
    required int position,
  }) : routineId = Value(routineId),
       exerciseId = Value(exerciseId),
       position = Value(position);
  static Insertable<RoutineExerciseRow> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<int>? exerciseId,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
    });
  }

  RoutineExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<int>? exerciseId,
    Value<int>? position,
  }) {
    return RoutineExercisesCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $RoutineSetsTable extends RoutineSets
    with TableInfo<$RoutineSetsTable, RoutineSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineExerciseIdMeta = const VerificationMeta(
    'routineExerciseId',
  );
  @override
  late final GeneratedColumn<int> routineExerciseId = GeneratedColumn<int>(
    'routine_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routine_exercises (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SetType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SetType>($RoutineSetsTable.$convertertype);
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxRepsMeta = const VerificationMeta(
    'maxReps',
  );
  @override
  late final GeneratedColumn<int> maxReps = GeneratedColumn<int>(
    'max_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineExerciseId,
    type,
    weightKg,
    reps,
    maxReps,
    durationSeconds,
    distanceKm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_exercise_id')) {
      context.handle(
        _routineExerciseIdMeta,
        routineExerciseId.isAcceptableOrUnknown(
          data['routine_exercise_id']!,
          _routineExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_routineExerciseIdMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('max_reps')) {
      context.handle(
        _maxRepsMeta,
        maxReps.isAcceptableOrUnknown(data['max_reps']!, _maxRepsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_exercise_id'],
      )!,
      type: $RoutineSetsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      maxReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_reps'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      ),
    );
  }

  @override
  $RoutineSetsTable createAlias(String alias) {
    return $RoutineSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SetType, int, int> $convertertype =
      const EnumIndexConverter<SetType>(SetType.values);
}

class RoutineSet extends DataClass implements Insertable<RoutineSet> {
  final int id;
  final int routineExerciseId;
  final SetType type;
  final double? weightKg;

  /// Min reps.
  final int? reps;

  /// Max reps of a Rep Range. Null means [reps] is a fixed number.
  final int? maxReps;
  final int? durationSeconds;
  final double? distanceKm;
  const RoutineSet({
    required this.id,
    required this.routineExerciseId,
    required this.type,
    this.weightKg,
    this.reps,
    this.maxReps,
    this.durationSeconds,
    this.distanceKm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_exercise_id'] = Variable<int>(routineExerciseId);
    {
      map['type'] = Variable<int>($RoutineSetsTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || maxReps != null) {
      map['max_reps'] = Variable<int>(maxReps);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    return map;
  }

  RoutineSetsCompanion toCompanion(bool nullToAbsent) {
    return RoutineSetsCompanion(
      id: Value(id),
      routineExerciseId: Value(routineExerciseId),
      type: Value(type),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      maxReps: maxReps == null && nullToAbsent
          ? const Value.absent()
          : Value(maxReps),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
    );
  }

  factory RoutineSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineSet(
      id: serializer.fromJson<int>(json['id']),
      routineExerciseId: serializer.fromJson<int>(json['routineExerciseId']),
      type: $RoutineSetsTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int?>(json['reps']),
      maxReps: serializer.fromJson<int?>(json['maxReps']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineExerciseId': serializer.toJson<int>(routineExerciseId),
      'type': serializer.toJson<int>(
        $RoutineSetsTable.$convertertype.toJson(type),
      ),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int?>(reps),
      'maxReps': serializer.toJson<int?>(maxReps),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'distanceKm': serializer.toJson<double?>(distanceKm),
    };
  }

  RoutineSet copyWith({
    int? id,
    int? routineExerciseId,
    SetType? type,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> maxReps = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> distanceKm = const Value.absent(),
  }) => RoutineSet(
    id: id ?? this.id,
    routineExerciseId: routineExerciseId ?? this.routineExerciseId,
    type: type ?? this.type,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps.present ? reps.value : this.reps,
    maxReps: maxReps.present ? maxReps.value : this.maxReps,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
  );
  RoutineSet copyWithCompanion(RoutineSetsCompanion data) {
    return RoutineSet(
      id: data.id.present ? data.id.value : this.id,
      routineExerciseId: data.routineExerciseId.present
          ? data.routineExerciseId.value
          : this.routineExerciseId,
      type: data.type.present ? data.type.value : this.type,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      maxReps: data.maxReps.present ? data.maxReps.value : this.maxReps,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSet(')
          ..write('id: $id, ')
          ..write('routineExerciseId: $routineExerciseId, ')
          ..write('type: $type, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('maxReps: $maxReps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineExerciseId,
    type,
    weightKg,
    reps,
    maxReps,
    durationSeconds,
    distanceKm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineSet &&
          other.id == this.id &&
          other.routineExerciseId == this.routineExerciseId &&
          other.type == this.type &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.maxReps == this.maxReps &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceKm == this.distanceKm);
}

class RoutineSetsCompanion extends UpdateCompanion<RoutineSet> {
  final Value<int> id;
  final Value<int> routineExerciseId;
  final Value<SetType> type;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> maxReps;
  final Value<int?> durationSeconds;
  final Value<double?> distanceKm;
  const RoutineSetsCompanion({
    this.id = const Value.absent(),
    this.routineExerciseId = const Value.absent(),
    this.type = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.maxReps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
  });
  RoutineSetsCompanion.insert({
    this.id = const Value.absent(),
    required int routineExerciseId,
    required SetType type,
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.maxReps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
  }) : routineExerciseId = Value(routineExerciseId),
       type = Value(type);
  static Insertable<RoutineSet> custom({
    Expression<int>? id,
    Expression<int>? routineExerciseId,
    Expression<int>? type,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? maxReps,
    Expression<int>? durationSeconds,
    Expression<double>? distanceKm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineExerciseId != null) 'routine_exercise_id': routineExerciseId,
      if (type != null) 'type': type,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (maxReps != null) 'max_reps': maxReps,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceKm != null) 'distance_km': distanceKm,
    });
  }

  RoutineSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineExerciseId,
    Value<SetType>? type,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? maxReps,
    Value<int?>? durationSeconds,
    Value<double?>? distanceKm,
  }) {
    return RoutineSetsCompanion(
      id: id ?? this.id,
      routineExerciseId: routineExerciseId ?? this.routineExerciseId,
      type: type ?? this.type,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      maxReps: maxReps ?? this.maxReps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineExerciseId.present) {
      map['routine_exercise_id'] = Variable<int>(routineExerciseId.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $RoutineSetsTable.$convertertype.toSql(type.value),
      );
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (maxReps.present) {
      map['max_reps'] = Variable<int>(maxReps.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSetsCompanion(')
          ..write('id: $id, ')
          ..write('routineExerciseId: $routineExerciseId, ')
          ..write('type: $type, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('maxReps: $maxReps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm')
          ..write(')'))
        .toString();
  }
}

class $ReviewSettingsRowsTable extends ReviewSettingsRows
    with TableInfo<$ReviewSettingsRowsTable, ReviewSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weekStartDayMeta = const VerificationMeta(
    'weekStartDay',
  );
  @override
  late final GeneratedColumn<int> weekStartDay = GeneratedColumn<int>(
    'week_start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(DateTime.monday),
  );
  static const VerificationMeta _reviewDayMeta = const VerificationMeta(
    'reviewDay',
  );
  @override
  late final GeneratedColumn<int> reviewDay = GeneratedColumn<int>(
    'review_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(DateTime.sunday),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(19),
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weekStartDay,
    reviewDay,
    hour,
    minute,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('week_start_day')) {
      context.handle(
        _weekStartDayMeta,
        weekStartDay.isAcceptableOrUnknown(
          data['week_start_day']!,
          _weekStartDayMeta,
        ),
      );
    }
    if (data.containsKey('review_day')) {
      context.handle(
        _reviewDayMeta,
        reviewDay.isAcceptableOrUnknown(data['review_day']!, _reviewDayMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weekStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start_day'],
      )!,
      reviewDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_day'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
    );
  }

  @override
  $ReviewSettingsRowsTable createAlias(String alias) {
    return $ReviewSettingsRowsTable(attachedDatabase, alias);
  }
}

class ReviewSettingsRow extends DataClass
    implements Insertable<ReviewSettingsRow> {
  final int id;
  final int weekStartDay;
  final int reviewDay;
  final int hour;
  final int minute;
  const ReviewSettingsRow({
    required this.id,
    required this.weekStartDay,
    required this.reviewDay,
    required this.hour,
    required this.minute,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['week_start_day'] = Variable<int>(weekStartDay);
    map['review_day'] = Variable<int>(reviewDay);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    return map;
  }

  ReviewSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return ReviewSettingsRowsCompanion(
      id: Value(id),
      weekStartDay: Value(weekStartDay),
      reviewDay: Value(reviewDay),
      hour: Value(hour),
      minute: Value(minute),
    );
  }

  factory ReviewSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      weekStartDay: serializer.fromJson<int>(json['weekStartDay']),
      reviewDay: serializer.fromJson<int>(json['reviewDay']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weekStartDay': serializer.toJson<int>(weekStartDay),
      'reviewDay': serializer.toJson<int>(reviewDay),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
    };
  }

  ReviewSettingsRow copyWith({
    int? id,
    int? weekStartDay,
    int? reviewDay,
    int? hour,
    int? minute,
  }) => ReviewSettingsRow(
    id: id ?? this.id,
    weekStartDay: weekStartDay ?? this.weekStartDay,
    reviewDay: reviewDay ?? this.reviewDay,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );
  ReviewSettingsRow copyWithCompanion(ReviewSettingsRowsCompanion data) {
    return ReviewSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      weekStartDay: data.weekStartDay.present
          ? data.weekStartDay.value
          : this.weekStartDay,
      reviewDay: data.reviewDay.present ? data.reviewDay.value : this.reviewDay,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewSettingsRow(')
          ..write('id: $id, ')
          ..write('weekStartDay: $weekStartDay, ')
          ..write('reviewDay: $reviewDay, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, weekStartDay, reviewDay, hour, minute);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewSettingsRow &&
          other.id == this.id &&
          other.weekStartDay == this.weekStartDay &&
          other.reviewDay == this.reviewDay &&
          other.hour == this.hour &&
          other.minute == this.minute);
}

class ReviewSettingsRowsCompanion extends UpdateCompanion<ReviewSettingsRow> {
  final Value<int> id;
  final Value<int> weekStartDay;
  final Value<int> reviewDay;
  final Value<int> hour;
  final Value<int> minute;
  const ReviewSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.weekStartDay = const Value.absent(),
    this.reviewDay = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
  });
  ReviewSettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    this.weekStartDay = const Value.absent(),
    this.reviewDay = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
  });
  static Insertable<ReviewSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? weekStartDay,
    Expression<int>? reviewDay,
    Expression<int>? hour,
    Expression<int>? minute,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weekStartDay != null) 'week_start_day': weekStartDay,
      if (reviewDay != null) 'review_day': reviewDay,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
    });
  }

  ReviewSettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? weekStartDay,
    Value<int>? reviewDay,
    Value<int>? hour,
    Value<int>? minute,
  }) {
    return ReviewSettingsRowsCompanion(
      id: id ?? this.id,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      reviewDay: reviewDay ?? this.reviewDay,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weekStartDay.present) {
      map['week_start_day'] = Variable<int>(weekStartDay.value);
    }
    if (reviewDay.present) {
      map['review_day'] = Variable<int>(reviewDay.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('weekStartDay: $weekStartDay, ')
          ..write('reviewDay: $reviewDay, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute')
          ..write(')'))
        .toString();
  }
}

class $AutoBackupRowsTable extends AutoBackupRows
    with TableInfo<$AutoBackupRowsTable, AutoBackupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutoBackupRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  @override
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReviewMeta = const VerificationMeta(
    'lastReview',
  );
  @override
  late final GeneratedColumn<DateTime> lastReview = GeneratedColumn<DateTime>(
    'last_review',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, folder, lastReview];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auto_backup_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutoBackupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('folder')) {
      context.handle(
        _folderMeta,
        folder.isAcceptableOrUnknown(data['folder']!, _folderMeta),
      );
    }
    if (data.containsKey('last_review')) {
      context.handle(
        _lastReviewMeta,
        lastReview.isAcceptableOrUnknown(data['last_review']!, _lastReviewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AutoBackupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutoBackupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      ),
      lastReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review'],
      ),
    );
  }

  @override
  $AutoBackupRowsTable createAlias(String alias) {
    return $AutoBackupRowsTable(attachedDatabase, alias);
  }
}

class AutoBackupRow extends DataClass implements Insertable<AutoBackupRow> {
  final int id;
  final String? folder;
  final DateTime? lastReview;
  const AutoBackupRow({required this.id, this.folder, this.lastReview});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || folder != null) {
      map['folder'] = Variable<String>(folder);
    }
    if (!nullToAbsent || lastReview != null) {
      map['last_review'] = Variable<DateTime>(lastReview);
    }
    return map;
  }

  AutoBackupRowsCompanion toCompanion(bool nullToAbsent) {
    return AutoBackupRowsCompanion(
      id: Value(id),
      folder: folder == null && nullToAbsent
          ? const Value.absent()
          : Value(folder),
      lastReview: lastReview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReview),
    );
  }

  factory AutoBackupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutoBackupRow(
      id: serializer.fromJson<int>(json['id']),
      folder: serializer.fromJson<String?>(json['folder']),
      lastReview: serializer.fromJson<DateTime?>(json['lastReview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'folder': serializer.toJson<String?>(folder),
      'lastReview': serializer.toJson<DateTime?>(lastReview),
    };
  }

  AutoBackupRow copyWith({
    int? id,
    Value<String?> folder = const Value.absent(),
    Value<DateTime?> lastReview = const Value.absent(),
  }) => AutoBackupRow(
    id: id ?? this.id,
    folder: folder.present ? folder.value : this.folder,
    lastReview: lastReview.present ? lastReview.value : this.lastReview,
  );
  AutoBackupRow copyWithCompanion(AutoBackupRowsCompanion data) {
    return AutoBackupRow(
      id: data.id.present ? data.id.value : this.id,
      folder: data.folder.present ? data.folder.value : this.folder,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutoBackupRow(')
          ..write('id: $id, ')
          ..write('folder: $folder, ')
          ..write('lastReview: $lastReview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, folder, lastReview);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutoBackupRow &&
          other.id == this.id &&
          other.folder == this.folder &&
          other.lastReview == this.lastReview);
}

class AutoBackupRowsCompanion extends UpdateCompanion<AutoBackupRow> {
  final Value<int> id;
  final Value<String?> folder;
  final Value<DateTime?> lastReview;
  const AutoBackupRowsCompanion({
    this.id = const Value.absent(),
    this.folder = const Value.absent(),
    this.lastReview = const Value.absent(),
  });
  AutoBackupRowsCompanion.insert({
    this.id = const Value.absent(),
    this.folder = const Value.absent(),
    this.lastReview = const Value.absent(),
  });
  static Insertable<AutoBackupRow> custom({
    Expression<int>? id,
    Expression<String>? folder,
    Expression<DateTime>? lastReview,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folder != null) 'folder': folder,
      if (lastReview != null) 'last_review': lastReview,
    });
  }

  AutoBackupRowsCompanion copyWith({
    Value<int>? id,
    Value<String?>? folder,
    Value<DateTime?>? lastReview,
  }) {
    return AutoBackupRowsCompanion(
      id: id ?? this.id,
      folder: folder ?? this.folder,
      lastReview: lastReview ?? this.lastReview,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<DateTime>(lastReview.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutoBackupRowsCompanion(')
          ..write('id: $id, ')
          ..write('folder: $folder, ')
          ..write('lastReview: $lastReview')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsRowsTable extends AppSettingsRows
    with TableInfo<$AppSettingsRowsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _defaultRestSecondsMeta =
      const VerificationMeta('defaultRestSeconds');
  @override
  late final GeneratedColumn<int> defaultRestSeconds = GeneratedColumn<int>(
    'default_rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _keepScreenOnMeta = const VerificationMeta(
    'keepScreenOn',
  );
  @override
  late final GeneratedColumn<bool> keepScreenOn = GeneratedColumn<bool>(
    'keep_screen_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_screen_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _vibrateOnRestEndMeta = const VerificationMeta(
    'vibrateOnRestEnd',
  );
  @override
  late final GeneratedColumn<bool> vibrateOnRestEnd = GeneratedColumn<bool>(
    'vibrate_on_rest_end',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vibrate_on_rest_end" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _restEndAlertMeta = const VerificationMeta(
    'restEndAlert',
  );
  @override
  late final GeneratedColumn<int> restEndAlert = GeneratedColumn<int>(
    'rest_end_alert',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _foodReminderOnMeta = const VerificationMeta(
    'foodReminderOn',
  );
  @override
  late final GeneratedColumn<bool> foodReminderOn = GeneratedColumn<bool>(
    'food_reminder_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("food_reminder_on" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _foodReminderMinute1Meta =
      const VerificationMeta('foodReminderMinute1');
  @override
  late final GeneratedColumn<int> foodReminderMinute1 = GeneratedColumn<int>(
    'food_reminder_minute1',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12 * 60 + 30),
  );
  static const VerificationMeta _foodReminderMinute2Meta =
      const VerificationMeta('foodReminderMinute2');
  @override
  late final GeneratedColumn<int> foodReminderMinute2 = GeneratedColumn<int>(
    'food_reminder_minute2',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(19 * 60 + 30),
  );
  static const VerificationMeta _weightReminderOnMeta = const VerificationMeta(
    'weightReminderOn',
  );
  @override
  late final GeneratedColumn<bool> weightReminderOn = GeneratedColumn<bool>(
    'weight_reminder_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weight_reminder_on" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weightReminderDayMeta = const VerificationMeta(
    'weightReminderDay',
  );
  @override
  late final GeneratedColumn<int> weightReminderDay = GeneratedColumn<int>(
    'weight_reminder_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(DateTime.monday),
  );
  static const VerificationMeta _weightReminderMinuteMeta =
      const VerificationMeta('weightReminderMinute');
  @override
  late final GeneratedColumn<int> weightReminderMinute = GeneratedColumn<int>(
    'weight_reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7 * 60),
  );
  static const VerificationMeta _eatingWindowOnMeta = const VerificationMeta(
    'eatingWindowOn',
  );
  @override
  late final GeneratedColumn<bool> eatingWindowOn = GeneratedColumn<bool>(
    'eating_window_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("eating_window_on" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _eatingWindowStartMeta = const VerificationMeta(
    'eatingWindowStart',
  );
  @override
  late final GeneratedColumn<int> eatingWindowStart = GeneratedColumn<int>(
    'eating_window_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12 * 60),
  );
  static const VerificationMeta _eatingWindowLengthMeta =
      const VerificationMeta('eatingWindowLength');
  @override
  late final GeneratedColumn<int> eatingWindowLength = GeneratedColumn<int>(
    'eating_window_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8 * 60),
  );
  static const VerificationMeta _addBurntToLeftMeta = const VerificationMeta(
    'addBurntToLeft',
  );
  @override
  late final GeneratedColumn<bool> addBurntToLeft = GeneratedColumn<bool>(
    'add_burnt_to_left',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("add_burnt_to_left" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sugarTargetGMeta = const VerificationMeta(
    'sugarTargetG',
  );
  @override
  late final GeneratedColumn<int> sugarTargetG = GeneratedColumn<int>(
    'sugar_target_g',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(defaultSugarTargetG),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultRestSeconds,
    keepScreenOn,
    vibrateOnRestEnd,
    restEndAlert,
    foodReminderOn,
    foodReminderMinute1,
    foodReminderMinute2,
    weightReminderOn,
    weightReminderDay,
    weightReminderMinute,
    eatingWindowOn,
    eatingWindowStart,
    eatingWindowLength,
    addBurntToLeft,
    sugarTargetG,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_rest_seconds')) {
      context.handle(
        _defaultRestSecondsMeta,
        defaultRestSeconds.isAcceptableOrUnknown(
          data['default_rest_seconds']!,
          _defaultRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('keep_screen_on')) {
      context.handle(
        _keepScreenOnMeta,
        keepScreenOn.isAcceptableOrUnknown(
          data['keep_screen_on']!,
          _keepScreenOnMeta,
        ),
      );
    }
    if (data.containsKey('vibrate_on_rest_end')) {
      context.handle(
        _vibrateOnRestEndMeta,
        vibrateOnRestEnd.isAcceptableOrUnknown(
          data['vibrate_on_rest_end']!,
          _vibrateOnRestEndMeta,
        ),
      );
    }
    if (data.containsKey('rest_end_alert')) {
      context.handle(
        _restEndAlertMeta,
        restEndAlert.isAcceptableOrUnknown(
          data['rest_end_alert']!,
          _restEndAlertMeta,
        ),
      );
    }
    if (data.containsKey('food_reminder_on')) {
      context.handle(
        _foodReminderOnMeta,
        foodReminderOn.isAcceptableOrUnknown(
          data['food_reminder_on']!,
          _foodReminderOnMeta,
        ),
      );
    }
    if (data.containsKey('food_reminder_minute1')) {
      context.handle(
        _foodReminderMinute1Meta,
        foodReminderMinute1.isAcceptableOrUnknown(
          data['food_reminder_minute1']!,
          _foodReminderMinute1Meta,
        ),
      );
    }
    if (data.containsKey('food_reminder_minute2')) {
      context.handle(
        _foodReminderMinute2Meta,
        foodReminderMinute2.isAcceptableOrUnknown(
          data['food_reminder_minute2']!,
          _foodReminderMinute2Meta,
        ),
      );
    }
    if (data.containsKey('weight_reminder_on')) {
      context.handle(
        _weightReminderOnMeta,
        weightReminderOn.isAcceptableOrUnknown(
          data['weight_reminder_on']!,
          _weightReminderOnMeta,
        ),
      );
    }
    if (data.containsKey('weight_reminder_day')) {
      context.handle(
        _weightReminderDayMeta,
        weightReminderDay.isAcceptableOrUnknown(
          data['weight_reminder_day']!,
          _weightReminderDayMeta,
        ),
      );
    }
    if (data.containsKey('weight_reminder_minute')) {
      context.handle(
        _weightReminderMinuteMeta,
        weightReminderMinute.isAcceptableOrUnknown(
          data['weight_reminder_minute']!,
          _weightReminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('eating_window_on')) {
      context.handle(
        _eatingWindowOnMeta,
        eatingWindowOn.isAcceptableOrUnknown(
          data['eating_window_on']!,
          _eatingWindowOnMeta,
        ),
      );
    }
    if (data.containsKey('eating_window_start')) {
      context.handle(
        _eatingWindowStartMeta,
        eatingWindowStart.isAcceptableOrUnknown(
          data['eating_window_start']!,
          _eatingWindowStartMeta,
        ),
      );
    }
    if (data.containsKey('eating_window_length')) {
      context.handle(
        _eatingWindowLengthMeta,
        eatingWindowLength.isAcceptableOrUnknown(
          data['eating_window_length']!,
          _eatingWindowLengthMeta,
        ),
      );
    }
    if (data.containsKey('add_burnt_to_left')) {
      context.handle(
        _addBurntToLeftMeta,
        addBurntToLeft.isAcceptableOrUnknown(
          data['add_burnt_to_left']!,
          _addBurntToLeftMeta,
        ),
      );
    }
    if (data.containsKey('sugar_target_g')) {
      context.handle(
        _sugarTargetGMeta,
        sugarTargetG.isAcceptableOrUnknown(
          data['sugar_target_g']!,
          _sugarTargetGMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      defaultRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_rest_seconds'],
      )!,
      keepScreenOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_screen_on'],
      )!,
      vibrateOnRestEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vibrate_on_rest_end'],
      )!,
      restEndAlert: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_end_alert'],
      )!,
      foodReminderOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}food_reminder_on'],
      )!,
      foodReminderMinute1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_reminder_minute1'],
      )!,
      foodReminderMinute2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_reminder_minute2'],
      )!,
      weightReminderOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weight_reminder_on'],
      )!,
      weightReminderDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_reminder_day'],
      )!,
      weightReminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_reminder_minute'],
      )!,
      eatingWindowOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}eating_window_on'],
      )!,
      eatingWindowStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eating_window_start'],
      )!,
      eatingWindowLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eating_window_length'],
      )!,
      addBurntToLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}add_burnt_to_left'],
      )!,
      sugarTargetG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sugar_target_g'],
      )!,
    );
  }

  @override
  $AppSettingsRowsTable createAlias(String alias) {
    return $AppSettingsRowsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final int defaultRestSeconds;
  final bool keepScreenOn;

  /// Replaced by [restEndAlert]; only read once, by the upgrade to v14.
  final bool vibrateOnRestEnd;

  /// `RestEndAlert` index: 0 Off, 1 Vibrate, 2 Soft sound, 3 Alarm sound.
  final int restEndAlert;
  final bool foodReminderOn;
  final int foodReminderMinute1;
  final int foodReminderMinute2;
  final bool weightReminderOn;
  final int weightReminderDay;
  final int weightReminderMinute;
  final bool eatingWindowOn;

  /// Minutes after midnight, and the eating minutes.
  final int eatingWindowStart;
  final int eatingWindowLength;

  /// Whether the calories left for a day include Calories Burnt.
  final bool addBurntToLeft;

  /// The Sugar Target: a daily limit in grams.
  final int sugarTargetG;
  const AppSettingsRow({
    required this.id,
    required this.defaultRestSeconds,
    required this.keepScreenOn,
    required this.vibrateOnRestEnd,
    required this.restEndAlert,
    required this.foodReminderOn,
    required this.foodReminderMinute1,
    required this.foodReminderMinute2,
    required this.weightReminderOn,
    required this.weightReminderDay,
    required this.weightReminderMinute,
    required this.eatingWindowOn,
    required this.eatingWindowStart,
    required this.eatingWindowLength,
    required this.addBurntToLeft,
    required this.sugarTargetG,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['default_rest_seconds'] = Variable<int>(defaultRestSeconds);
    map['keep_screen_on'] = Variable<bool>(keepScreenOn);
    map['vibrate_on_rest_end'] = Variable<bool>(vibrateOnRestEnd);
    map['rest_end_alert'] = Variable<int>(restEndAlert);
    map['food_reminder_on'] = Variable<bool>(foodReminderOn);
    map['food_reminder_minute1'] = Variable<int>(foodReminderMinute1);
    map['food_reminder_minute2'] = Variable<int>(foodReminderMinute2);
    map['weight_reminder_on'] = Variable<bool>(weightReminderOn);
    map['weight_reminder_day'] = Variable<int>(weightReminderDay);
    map['weight_reminder_minute'] = Variable<int>(weightReminderMinute);
    map['eating_window_on'] = Variable<bool>(eatingWindowOn);
    map['eating_window_start'] = Variable<int>(eatingWindowStart);
    map['eating_window_length'] = Variable<int>(eatingWindowLength);
    map['add_burnt_to_left'] = Variable<bool>(addBurntToLeft);
    map['sugar_target_g'] = Variable<int>(sugarTargetG);
    return map;
  }

  AppSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsRowsCompanion(
      id: Value(id),
      defaultRestSeconds: Value(defaultRestSeconds),
      keepScreenOn: Value(keepScreenOn),
      vibrateOnRestEnd: Value(vibrateOnRestEnd),
      restEndAlert: Value(restEndAlert),
      foodReminderOn: Value(foodReminderOn),
      foodReminderMinute1: Value(foodReminderMinute1),
      foodReminderMinute2: Value(foodReminderMinute2),
      weightReminderOn: Value(weightReminderOn),
      weightReminderDay: Value(weightReminderDay),
      weightReminderMinute: Value(weightReminderMinute),
      eatingWindowOn: Value(eatingWindowOn),
      eatingWindowStart: Value(eatingWindowStart),
      eatingWindowLength: Value(eatingWindowLength),
      addBurntToLeft: Value(addBurntToLeft),
      sugarTargetG: Value(sugarTargetG),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      defaultRestSeconds: serializer.fromJson<int>(json['defaultRestSeconds']),
      keepScreenOn: serializer.fromJson<bool>(json['keepScreenOn']),
      vibrateOnRestEnd: serializer.fromJson<bool>(json['vibrateOnRestEnd']),
      restEndAlert: serializer.fromJson<int>(json['restEndAlert']),
      foodReminderOn: serializer.fromJson<bool>(json['foodReminderOn']),
      foodReminderMinute1: serializer.fromJson<int>(
        json['foodReminderMinute1'],
      ),
      foodReminderMinute2: serializer.fromJson<int>(
        json['foodReminderMinute2'],
      ),
      weightReminderOn: serializer.fromJson<bool>(json['weightReminderOn']),
      weightReminderDay: serializer.fromJson<int>(json['weightReminderDay']),
      weightReminderMinute: serializer.fromJson<int>(
        json['weightReminderMinute'],
      ),
      eatingWindowOn: serializer.fromJson<bool>(json['eatingWindowOn']),
      eatingWindowStart: serializer.fromJson<int>(json['eatingWindowStart']),
      eatingWindowLength: serializer.fromJson<int>(json['eatingWindowLength']),
      addBurntToLeft: serializer.fromJson<bool>(json['addBurntToLeft']),
      sugarTargetG: serializer.fromJson<int>(json['sugarTargetG']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'defaultRestSeconds': serializer.toJson<int>(defaultRestSeconds),
      'keepScreenOn': serializer.toJson<bool>(keepScreenOn),
      'vibrateOnRestEnd': serializer.toJson<bool>(vibrateOnRestEnd),
      'restEndAlert': serializer.toJson<int>(restEndAlert),
      'foodReminderOn': serializer.toJson<bool>(foodReminderOn),
      'foodReminderMinute1': serializer.toJson<int>(foodReminderMinute1),
      'foodReminderMinute2': serializer.toJson<int>(foodReminderMinute2),
      'weightReminderOn': serializer.toJson<bool>(weightReminderOn),
      'weightReminderDay': serializer.toJson<int>(weightReminderDay),
      'weightReminderMinute': serializer.toJson<int>(weightReminderMinute),
      'eatingWindowOn': serializer.toJson<bool>(eatingWindowOn),
      'eatingWindowStart': serializer.toJson<int>(eatingWindowStart),
      'eatingWindowLength': serializer.toJson<int>(eatingWindowLength),
      'addBurntToLeft': serializer.toJson<bool>(addBurntToLeft),
      'sugarTargetG': serializer.toJson<int>(sugarTargetG),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    int? defaultRestSeconds,
    bool? keepScreenOn,
    bool? vibrateOnRestEnd,
    int? restEndAlert,
    bool? foodReminderOn,
    int? foodReminderMinute1,
    int? foodReminderMinute2,
    bool? weightReminderOn,
    int? weightReminderDay,
    int? weightReminderMinute,
    bool? eatingWindowOn,
    int? eatingWindowStart,
    int? eatingWindowLength,
    bool? addBurntToLeft,
    int? sugarTargetG,
  }) => AppSettingsRow(
    id: id ?? this.id,
    defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    vibrateOnRestEnd: vibrateOnRestEnd ?? this.vibrateOnRestEnd,
    restEndAlert: restEndAlert ?? this.restEndAlert,
    foodReminderOn: foodReminderOn ?? this.foodReminderOn,
    foodReminderMinute1: foodReminderMinute1 ?? this.foodReminderMinute1,
    foodReminderMinute2: foodReminderMinute2 ?? this.foodReminderMinute2,
    weightReminderOn: weightReminderOn ?? this.weightReminderOn,
    weightReminderDay: weightReminderDay ?? this.weightReminderDay,
    weightReminderMinute: weightReminderMinute ?? this.weightReminderMinute,
    eatingWindowOn: eatingWindowOn ?? this.eatingWindowOn,
    eatingWindowStart: eatingWindowStart ?? this.eatingWindowStart,
    eatingWindowLength: eatingWindowLength ?? this.eatingWindowLength,
    addBurntToLeft: addBurntToLeft ?? this.addBurntToLeft,
    sugarTargetG: sugarTargetG ?? this.sugarTargetG,
  );
  AppSettingsRow copyWithCompanion(AppSettingsRowsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      defaultRestSeconds: data.defaultRestSeconds.present
          ? data.defaultRestSeconds.value
          : this.defaultRestSeconds,
      keepScreenOn: data.keepScreenOn.present
          ? data.keepScreenOn.value
          : this.keepScreenOn,
      vibrateOnRestEnd: data.vibrateOnRestEnd.present
          ? data.vibrateOnRestEnd.value
          : this.vibrateOnRestEnd,
      restEndAlert: data.restEndAlert.present
          ? data.restEndAlert.value
          : this.restEndAlert,
      foodReminderOn: data.foodReminderOn.present
          ? data.foodReminderOn.value
          : this.foodReminderOn,
      foodReminderMinute1: data.foodReminderMinute1.present
          ? data.foodReminderMinute1.value
          : this.foodReminderMinute1,
      foodReminderMinute2: data.foodReminderMinute2.present
          ? data.foodReminderMinute2.value
          : this.foodReminderMinute2,
      weightReminderOn: data.weightReminderOn.present
          ? data.weightReminderOn.value
          : this.weightReminderOn,
      weightReminderDay: data.weightReminderDay.present
          ? data.weightReminderDay.value
          : this.weightReminderDay,
      weightReminderMinute: data.weightReminderMinute.present
          ? data.weightReminderMinute.value
          : this.weightReminderMinute,
      eatingWindowOn: data.eatingWindowOn.present
          ? data.eatingWindowOn.value
          : this.eatingWindowOn,
      eatingWindowStart: data.eatingWindowStart.present
          ? data.eatingWindowStart.value
          : this.eatingWindowStart,
      eatingWindowLength: data.eatingWindowLength.present
          ? data.eatingWindowLength.value
          : this.eatingWindowLength,
      addBurntToLeft: data.addBurntToLeft.present
          ? data.addBurntToLeft.value
          : this.addBurntToLeft,
      sugarTargetG: data.sugarTargetG.present
          ? data.sugarTargetG.value
          : this.sugarTargetG,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('defaultRestSeconds: $defaultRestSeconds, ')
          ..write('keepScreenOn: $keepScreenOn, ')
          ..write('vibrateOnRestEnd: $vibrateOnRestEnd, ')
          ..write('restEndAlert: $restEndAlert, ')
          ..write('foodReminderOn: $foodReminderOn, ')
          ..write('foodReminderMinute1: $foodReminderMinute1, ')
          ..write('foodReminderMinute2: $foodReminderMinute2, ')
          ..write('weightReminderOn: $weightReminderOn, ')
          ..write('weightReminderDay: $weightReminderDay, ')
          ..write('weightReminderMinute: $weightReminderMinute, ')
          ..write('eatingWindowOn: $eatingWindowOn, ')
          ..write('eatingWindowStart: $eatingWindowStart, ')
          ..write('eatingWindowLength: $eatingWindowLength, ')
          ..write('addBurntToLeft: $addBurntToLeft, ')
          ..write('sugarTargetG: $sugarTargetG')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    defaultRestSeconds,
    keepScreenOn,
    vibrateOnRestEnd,
    restEndAlert,
    foodReminderOn,
    foodReminderMinute1,
    foodReminderMinute2,
    weightReminderOn,
    weightReminderDay,
    weightReminderMinute,
    eatingWindowOn,
    eatingWindowStart,
    eatingWindowLength,
    addBurntToLeft,
    sugarTargetG,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.defaultRestSeconds == this.defaultRestSeconds &&
          other.keepScreenOn == this.keepScreenOn &&
          other.vibrateOnRestEnd == this.vibrateOnRestEnd &&
          other.restEndAlert == this.restEndAlert &&
          other.foodReminderOn == this.foodReminderOn &&
          other.foodReminderMinute1 == this.foodReminderMinute1 &&
          other.foodReminderMinute2 == this.foodReminderMinute2 &&
          other.weightReminderOn == this.weightReminderOn &&
          other.weightReminderDay == this.weightReminderDay &&
          other.weightReminderMinute == this.weightReminderMinute &&
          other.eatingWindowOn == this.eatingWindowOn &&
          other.eatingWindowStart == this.eatingWindowStart &&
          other.eatingWindowLength == this.eatingWindowLength &&
          other.addBurntToLeft == this.addBurntToLeft &&
          other.sugarTargetG == this.sugarTargetG);
}

class AppSettingsRowsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<int> defaultRestSeconds;
  final Value<bool> keepScreenOn;
  final Value<bool> vibrateOnRestEnd;
  final Value<int> restEndAlert;
  final Value<bool> foodReminderOn;
  final Value<int> foodReminderMinute1;
  final Value<int> foodReminderMinute2;
  final Value<bool> weightReminderOn;
  final Value<int> weightReminderDay;
  final Value<int> weightReminderMinute;
  final Value<bool> eatingWindowOn;
  final Value<int> eatingWindowStart;
  final Value<int> eatingWindowLength;
  final Value<bool> addBurntToLeft;
  final Value<int> sugarTargetG;
  const AppSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.defaultRestSeconds = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
    this.vibrateOnRestEnd = const Value.absent(),
    this.restEndAlert = const Value.absent(),
    this.foodReminderOn = const Value.absent(),
    this.foodReminderMinute1 = const Value.absent(),
    this.foodReminderMinute2 = const Value.absent(),
    this.weightReminderOn = const Value.absent(),
    this.weightReminderDay = const Value.absent(),
    this.weightReminderMinute = const Value.absent(),
    this.eatingWindowOn = const Value.absent(),
    this.eatingWindowStart = const Value.absent(),
    this.eatingWindowLength = const Value.absent(),
    this.addBurntToLeft = const Value.absent(),
    this.sugarTargetG = const Value.absent(),
  });
  AppSettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    this.defaultRestSeconds = const Value.absent(),
    this.keepScreenOn = const Value.absent(),
    this.vibrateOnRestEnd = const Value.absent(),
    this.restEndAlert = const Value.absent(),
    this.foodReminderOn = const Value.absent(),
    this.foodReminderMinute1 = const Value.absent(),
    this.foodReminderMinute2 = const Value.absent(),
    this.weightReminderOn = const Value.absent(),
    this.weightReminderDay = const Value.absent(),
    this.weightReminderMinute = const Value.absent(),
    this.eatingWindowOn = const Value.absent(),
    this.eatingWindowStart = const Value.absent(),
    this.eatingWindowLength = const Value.absent(),
    this.addBurntToLeft = const Value.absent(),
    this.sugarTargetG = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? defaultRestSeconds,
    Expression<bool>? keepScreenOn,
    Expression<bool>? vibrateOnRestEnd,
    Expression<int>? restEndAlert,
    Expression<bool>? foodReminderOn,
    Expression<int>? foodReminderMinute1,
    Expression<int>? foodReminderMinute2,
    Expression<bool>? weightReminderOn,
    Expression<int>? weightReminderDay,
    Expression<int>? weightReminderMinute,
    Expression<bool>? eatingWindowOn,
    Expression<int>? eatingWindowStart,
    Expression<int>? eatingWindowLength,
    Expression<bool>? addBurntToLeft,
    Expression<int>? sugarTargetG,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultRestSeconds != null)
        'default_rest_seconds': defaultRestSeconds,
      if (keepScreenOn != null) 'keep_screen_on': keepScreenOn,
      if (vibrateOnRestEnd != null) 'vibrate_on_rest_end': vibrateOnRestEnd,
      if (restEndAlert != null) 'rest_end_alert': restEndAlert,
      if (foodReminderOn != null) 'food_reminder_on': foodReminderOn,
      if (foodReminderMinute1 != null)
        'food_reminder_minute1': foodReminderMinute1,
      if (foodReminderMinute2 != null)
        'food_reminder_minute2': foodReminderMinute2,
      if (weightReminderOn != null) 'weight_reminder_on': weightReminderOn,
      if (weightReminderDay != null) 'weight_reminder_day': weightReminderDay,
      if (weightReminderMinute != null)
        'weight_reminder_minute': weightReminderMinute,
      if (eatingWindowOn != null) 'eating_window_on': eatingWindowOn,
      if (eatingWindowStart != null) 'eating_window_start': eatingWindowStart,
      if (eatingWindowLength != null)
        'eating_window_length': eatingWindowLength,
      if (addBurntToLeft != null) 'add_burnt_to_left': addBurntToLeft,
      if (sugarTargetG != null) 'sugar_target_g': sugarTargetG,
    });
  }

  AppSettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? defaultRestSeconds,
    Value<bool>? keepScreenOn,
    Value<bool>? vibrateOnRestEnd,
    Value<int>? restEndAlert,
    Value<bool>? foodReminderOn,
    Value<int>? foodReminderMinute1,
    Value<int>? foodReminderMinute2,
    Value<bool>? weightReminderOn,
    Value<int>? weightReminderDay,
    Value<int>? weightReminderMinute,
    Value<bool>? eatingWindowOn,
    Value<int>? eatingWindowStart,
    Value<int>? eatingWindowLength,
    Value<bool>? addBurntToLeft,
    Value<int>? sugarTargetG,
  }) {
    return AppSettingsRowsCompanion(
      id: id ?? this.id,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      vibrateOnRestEnd: vibrateOnRestEnd ?? this.vibrateOnRestEnd,
      restEndAlert: restEndAlert ?? this.restEndAlert,
      foodReminderOn: foodReminderOn ?? this.foodReminderOn,
      foodReminderMinute1: foodReminderMinute1 ?? this.foodReminderMinute1,
      foodReminderMinute2: foodReminderMinute2 ?? this.foodReminderMinute2,
      weightReminderOn: weightReminderOn ?? this.weightReminderOn,
      weightReminderDay: weightReminderDay ?? this.weightReminderDay,
      weightReminderMinute: weightReminderMinute ?? this.weightReminderMinute,
      eatingWindowOn: eatingWindowOn ?? this.eatingWindowOn,
      eatingWindowStart: eatingWindowStart ?? this.eatingWindowStart,
      eatingWindowLength: eatingWindowLength ?? this.eatingWindowLength,
      addBurntToLeft: addBurntToLeft ?? this.addBurntToLeft,
      sugarTargetG: sugarTargetG ?? this.sugarTargetG,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultRestSeconds.present) {
      map['default_rest_seconds'] = Variable<int>(defaultRestSeconds.value);
    }
    if (keepScreenOn.present) {
      map['keep_screen_on'] = Variable<bool>(keepScreenOn.value);
    }
    if (vibrateOnRestEnd.present) {
      map['vibrate_on_rest_end'] = Variable<bool>(vibrateOnRestEnd.value);
    }
    if (restEndAlert.present) {
      map['rest_end_alert'] = Variable<int>(restEndAlert.value);
    }
    if (foodReminderOn.present) {
      map['food_reminder_on'] = Variable<bool>(foodReminderOn.value);
    }
    if (foodReminderMinute1.present) {
      map['food_reminder_minute1'] = Variable<int>(foodReminderMinute1.value);
    }
    if (foodReminderMinute2.present) {
      map['food_reminder_minute2'] = Variable<int>(foodReminderMinute2.value);
    }
    if (weightReminderOn.present) {
      map['weight_reminder_on'] = Variable<bool>(weightReminderOn.value);
    }
    if (weightReminderDay.present) {
      map['weight_reminder_day'] = Variable<int>(weightReminderDay.value);
    }
    if (weightReminderMinute.present) {
      map['weight_reminder_minute'] = Variable<int>(weightReminderMinute.value);
    }
    if (eatingWindowOn.present) {
      map['eating_window_on'] = Variable<bool>(eatingWindowOn.value);
    }
    if (eatingWindowStart.present) {
      map['eating_window_start'] = Variable<int>(eatingWindowStart.value);
    }
    if (eatingWindowLength.present) {
      map['eating_window_length'] = Variable<int>(eatingWindowLength.value);
    }
    if (addBurntToLeft.present) {
      map['add_burnt_to_left'] = Variable<bool>(addBurntToLeft.value);
    }
    if (sugarTargetG.present) {
      map['sugar_target_g'] = Variable<int>(sugarTargetG.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('defaultRestSeconds: $defaultRestSeconds, ')
          ..write('keepScreenOn: $keepScreenOn, ')
          ..write('vibrateOnRestEnd: $vibrateOnRestEnd, ')
          ..write('restEndAlert: $restEndAlert, ')
          ..write('foodReminderOn: $foodReminderOn, ')
          ..write('foodReminderMinute1: $foodReminderMinute1, ')
          ..write('foodReminderMinute2: $foodReminderMinute2, ')
          ..write('weightReminderOn: $weightReminderOn, ')
          ..write('weightReminderDay: $weightReminderDay, ')
          ..write('weightReminderMinute: $weightReminderMinute, ')
          ..write('eatingWindowOn: $eatingWindowOn, ')
          ..write('eatingWindowStart: $eatingWindowStart, ')
          ..write('eatingWindowLength: $eatingWindowLength, ')
          ..write('addBurntToLeft: $addBurntToLeft, ')
          ..write('sugarTargetG: $sugarTargetG')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $WeightEntriesTable weightEntries = $WeightEntriesTable(this);
  late final $FoodsTable foods = $FoodsTable(this);
  late final $MealSlotsTable mealSlots = $MealSlotsTable(this);
  late final $SkippedMealSlotsTable skippedMealSlots = $SkippedMealSlotsTable(
    this,
  );
  late final $FoodLogEntriesTable foodLogEntries = $FoodLogEntriesTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $ServingsTable servings = $ServingsTable(this);
  late final $EntryServingsTable entryServings = $EntryServingsTable(this);
  late final $TargetOverridesTable targetOverrides = $TargetOverridesTable(
    this,
  );
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $WorkoutExercisesTable workoutExercises = $WorkoutExercisesTable(
    this,
  );
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $SavedMealsTable savedMeals = $SavedMealsTable(this);
  late final $SavedMealItemsTable savedMealItems = $SavedMealItemsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $RecipeIngredientsTable recipeIngredients =
      $RecipeIngredientsTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $RoutineExercisesTable routineExercises = $RoutineExercisesTable(
    this,
  );
  late final $RoutineSetsTable routineSets = $RoutineSetsTable(this);
  late final $ReviewSettingsRowsTable reviewSettingsRows =
      $ReviewSettingsRowsTable(this);
  late final $AutoBackupRowsTable autoBackupRows = $AutoBackupRowsTable(this);
  late final $AppSettingsRowsTable appSettingsRows = $AppSettingsRowsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    weightEntries,
    foods,
    mealSlots,
    skippedMealSlots,
    foodLogEntries,
    exercises,
    servings,
    entryServings,
    targetOverrides,
    workouts,
    workoutExercises,
    workoutSets,
    savedMeals,
    savedMealItems,
    recipes,
    recipeIngredients,
    routines,
    routineExercises,
    routineSets,
    reviewSettingsRows,
    autoBackupRows,
    appSettingsRows,
  ];
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  required Sex sex,
  required int ageYears,
  required double heightCm,
  required double weightKg,
  required ActivityLevel activity,
  required Goal goal,
  required double rateKgPerWeek,
  Value<String?> name,
  Value<String?> photoBase64,
  Value<double?> goalWeightKg,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  Value<Sex> sex,
  Value<int> ageYears,
  Value<double> heightCm,
  Value<double> weightKg,
  Value<ActivityLevel> activity,
  Value<Goal> goal,
  Value<double> rateKgPerWeek,
  Value<String?> name,
  Value<String?> photoBase64,
  Value<double?> goalWeightKg,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Sex, Sex, int> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get ageYears => $composableBuilder(
    column: $table.ageYears,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActivityLevel, ActivityLevel, int>
  get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Goal, Goal, int> get goal =>
      $composableBuilder(
        column: $table.goal,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoBase64 => $composableBuilder(
    column: $table.photoBase64,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageYears => $composableBuilder(
    column: $table.ageYears,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoBase64 => $composableBuilder(
    column: $table.photoBase64,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Sex, int> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get ageYears =>
      $composableBuilder(column: $table.ageYears, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityLevel, int> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Goal, int> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoBase64 => $composableBuilder(
    column: $table.photoBase64,
    builder: (column) => column,
  );

  GeneratedColumn<double> get goalWeightKg => $composableBuilder(
    column: $table.goalWeightKg,
    builder: (column) => column,
  );
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Sex> sex = const Value.absent(),
                Value<int> ageYears = const Value.absent(),
                Value<double> heightCm = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<ActivityLevel> activity = const Value.absent(),
                Value<Goal> goal = const Value.absent(),
                Value<double> rateKgPerWeek = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> photoBase64 = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                sex: sex,
                ageYears: ageYears,
                heightCm: heightCm,
                weightKg: weightKg,
                activity: activity,
                goal: goal,
                rateKgPerWeek: rateKgPerWeek,
                name: name,
                photoBase64: photoBase64,
                goalWeightKg: goalWeightKg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Sex sex,
                required int ageYears,
                required double heightCm,
                required double weightKg,
                required ActivityLevel activity,
                required Goal goal,
                required double rateKgPerWeek,
                Value<String?> name = const Value.absent(),
                Value<String?> photoBase64 = const Value.absent(),
                Value<double?> goalWeightKg = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                sex: sex,
                ageYears: ageYears,
                heightCm: heightCm,
                weightKg: weightKg,
                activity: activity,
                goal: goal,
                rateKgPerWeek: rateKgPerWeek,
                name: name,
                photoBase64: photoBase64,
                goalWeightKg: goalWeightKg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$WeightEntriesTableCreateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      required DateTime date,
      required double kg,
    });
typedef $$WeightEntriesTableUpdateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<double> kg,
    });

class $$WeightEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get kg =>
      $composableBuilder(column: $table.kg, builder: (column) => column);
}

class $$WeightEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightEntriesTable,
          WeightEntry,
          $$WeightEntriesTableFilterComposer,
          $$WeightEntriesTableOrderingComposer,
          $$WeightEntriesTableAnnotationComposer,
          $$WeightEntriesTableCreateCompanionBuilder,
          $$WeightEntriesTableUpdateCompanionBuilder,
          (
            WeightEntry,
            BaseReferences<_$AppDatabase, $WeightEntriesTable, WeightEntry>,
          ),
          WeightEntry,
          PrefetchHooks Function()
        > {
  $$WeightEntriesTableTableManager(_$AppDatabase db, $WeightEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<double> kg = const Value.absent(),
          }) => WeightEntriesCompanion(id: id, date: date, kg: kg),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required double kg,
          }) => WeightEntriesCompanion.insert(id: id, date: date, kg: kg),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightEntriesTable, WeightEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeightEntriesTable,
                    WeightEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightEntriesTable,
      WeightEntry,
      $$WeightEntriesTableFilterComposer,
      $$WeightEntriesTableOrderingComposer,
      $$WeightEntriesTableAnnotationComposer,
      $$WeightEntriesTableCreateCompanionBuilder,
      $$WeightEntriesTableUpdateCompanionBuilder,
      (
        WeightEntry,
        BaseReferences<_$AppDatabase, $WeightEntriesTable, WeightEntry>,
      ),
      WeightEntry,
      PrefetchHooks Function()
    >;
typedef $$FoodsTableCreateCompanionBuilder = FoodsCompanion Function({
  Value<double?> energyKcal,
  Value<double?> proteinG,
  Value<double?> carbohydrateG,
  Value<double?> sugarG,
  Value<double?> fiberG,
  Value<double?> fatG,
  Value<double?> saturatedFatG,
  Value<double?> sodiumMg,
  Value<double?> cholesterolMg,
  Value<double?> potassiumMg,
  Value<double?> calciumMg,
  Value<double?> phosphorusMg,
  Value<double?> ironMg,
  Value<double?> zincMg,
  Value<double?> copperMg,
  Value<double?> vitaminAUg,
  Value<double?> thiaminMg,
  Value<double?> riboflavinMg,
  Value<double?> niacinMg,
  Value<double?> vitaminCMg,
  Value<int> id,
  required String name,
  required FoodSource source,
  Value<String?> barcode,
  Value<double?> usualGrams,
});
typedef $$FoodsTableUpdateCompanionBuilder = FoodsCompanion Function({
  Value<double?> energyKcal,
  Value<double?> proteinG,
  Value<double?> carbohydrateG,
  Value<double?> sugarG,
  Value<double?> fiberG,
  Value<double?> fatG,
  Value<double?> saturatedFatG,
  Value<double?> sodiumMg,
  Value<double?> cholesterolMg,
  Value<double?> potassiumMg,
  Value<double?> calciumMg,
  Value<double?> phosphorusMg,
  Value<double?> ironMg,
  Value<double?> zincMg,
  Value<double?> copperMg,
  Value<double?> vitaminAUg,
  Value<double?> thiaminMg,
  Value<double?> riboflavinMg,
  Value<double?> niacinMg,
  Value<double?> vitaminCMg,
  Value<int> id,
  Value<String> name,
  Value<FoodSource> source,
  Value<String?> barcode,
  Value<double?> usualGrams,
});

final class $$FoodsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodsTable, FoodRow> {
  $$FoodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FoodLogEntriesTable, List<FoodLogEntryRow>>
  _foodLogEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodLogEntries,
    aliasName: 'foods__id__food_log_entries__food_id',
  );

  $$FoodLogEntriesTableProcessedTableManager get foodLogEntriesRefs {
    final manager = $$FoodLogEntriesTableTableManager(
      $_db,
      $_db.foodLogEntries,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodLogEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ServingsTable, List<ServingRow>>
  _servingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.servings,
    aliasName: 'foods__id__servings__food_id',
  );

  $$ServingsTableProcessedTableManager get servingsRefs {
    final manager = $$ServingsTableTableManager(
      $_db,
      $_db.servings,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_servingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItemRow>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'foods__id__saved_meal_items__food_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipesTable, List<RecipeRow>> _recipesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.recipes,
    aliasName: 'foods__id__recipes__food_id',
  );

  $$RecipesTableProcessedTableManager get recipesRefs {
    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodsTableFilterComposer extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarG => $composableBuilder(
    column: $table.sugarG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get copperMg => $composableBuilder(
    column: $table.copperMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thiaminMg => $composableBuilder(
    column: $table.thiaminMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get niacinMg => $composableBuilder(
    column: $table.niacinMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FoodSource, FoodSource, int> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get usualGrams => $composableBuilder(
    column: $table.usualGrams,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> foodLogEntriesRefs(
    Expression<bool> Function($$FoodLogEntriesTableFilterComposer f) f,
  ) {
    final $$FoodLogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> servingsRefs(
    Expression<bool> Function($$ServingsTableFilterComposer f) f,
  ) {
    final $$ServingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servings,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServingsTableFilterComposer(
            $db: $db,
            $table: $db.servings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipesRefs(
    Expression<bool> Function($$RecipesTableFilterComposer f) f,
  ) {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarG => $composableBuilder(
    column: $table.sugarG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get copperMg => $composableBuilder(
    column: $table.copperMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thiaminMg => $composableBuilder(
    column: $table.thiaminMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get niacinMg => $composableBuilder(
    column: $table.niacinMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get usualGrams => $composableBuilder(
    column: $table.usualGrams,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugarG =>
      $composableBuilder(column: $table.sugarG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get zincMg =>
      $composableBuilder(column: $table.zincMg, builder: (column) => column);

  GeneratedColumn<double> get copperMg =>
      $composableBuilder(column: $table.copperMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get thiaminMg =>
      $composableBuilder(column: $table.thiaminMg, builder: (column) => column);

  GeneratedColumn<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get niacinMg =>
      $composableBuilder(column: $table.niacinMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodSource, int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get usualGrams => $composableBuilder(
    column: $table.usualGrams,
    builder: (column) => column,
  );

  Expression<T> foodLogEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodLogEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodLogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> servingsRefs<T extends Object>(
    Expression<T> Function($$ServingsTableAnnotationComposer a) f,
  ) {
    final $$ServingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servings,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServingsTableAnnotationComposer(
            $db: $db,
            $table: $db.servings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recipesRefs<T extends Object>(
    Expression<T> Function($$RecipesTableAnnotationComposer a) f,
  ) {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodsTable,
          FoodRow,
          $$FoodsTableFilterComposer,
          $$FoodsTableOrderingComposer,
          $$FoodsTableAnnotationComposer,
          $$FoodsTableCreateCompanionBuilder,
          $$FoodsTableUpdateCompanionBuilder,
          (FoodRow, $$FoodsTableReferences),
          FoodRow,
          PrefetchHooks Function({
            bool foodLogEntriesRefs,
            bool servingsRefs,
            bool savedMealItemsRefs,
            bool recipesRefs,
          })
        > {
  $$FoodsTableTableManager(_$AppDatabase db, $FoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbohydrateG = const Value.absent(),
                Value<double?> sugarG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> phosphorusMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> copperMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> thiaminMg = const Value.absent(),
                Value<double?> riboflavinMg = const Value.absent(),
                Value<double?> niacinMg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<FoodSource> source = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double?> usualGrams = const Value.absent(),
              }) => FoodsCompanion(
                energyKcal: energyKcal,
                proteinG: proteinG,
                carbohydrateG: carbohydrateG,
                sugarG: sugarG,
                fiberG: fiberG,
                fatG: fatG,
                saturatedFatG: saturatedFatG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                phosphorusMg: phosphorusMg,
                ironMg: ironMg,
                zincMg: zincMg,
                copperMg: copperMg,
                vitaminAUg: vitaminAUg,
                thiaminMg: thiaminMg,
                riboflavinMg: riboflavinMg,
                niacinMg: niacinMg,
                vitaminCMg: vitaminCMg,
                id: id,
                name: name,
                source: source,
                barcode: barcode,
                usualGrams: usualGrams,
              ),
          createCompanionCallback:
              ({
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbohydrateG = const Value.absent(),
                Value<double?> sugarG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> phosphorusMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> copperMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> thiaminMg = const Value.absent(),
                Value<double?> riboflavinMg = const Value.absent(),
                Value<double?> niacinMg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String name,
                required FoodSource source,
                Value<String?> barcode = const Value.absent(),
                Value<double?> usualGrams = const Value.absent(),
              }) => FoodsCompanion.insert(
                energyKcal: energyKcal,
                proteinG: proteinG,
                carbohydrateG: carbohydrateG,
                sugarG: sugarG,
                fiberG: fiberG,
                fatG: fatG,
                saturatedFatG: saturatedFatG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                phosphorusMg: phosphorusMg,
                ironMg: ironMg,
                zincMg: zincMg,
                copperMg: copperMg,
                vitaminAUg: vitaminAUg,
                thiaminMg: thiaminMg,
                riboflavinMg: riboflavinMg,
                niacinMg: niacinMg,
                vitaminCMg: vitaminCMg,
                id: id,
                name: name,
                source: source,
                barcode: barcode,
                usualGrams: usualGrams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodsTable, FoodRow>(table),
                  $$FoodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                foodLogEntriesRefs = false,
                servingsRefs = false,
                savedMealItemsRefs = false,
                recipesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (foodLogEntriesRefs) db.foodLogEntries,
                    if (servingsRefs) db.servings,
                    if (savedMealItemsRefs) db.savedMealItems,
                    if (recipesRefs) db.recipes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (foodLogEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodRow,
                          $FoodsTable,
                          FoodLogEntryRow,
                          $FoodLogEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._foodLogEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).foodLogEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (servingsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodRow,
                          $FoodsTable,
                          ServingRow,
                          $ServingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._servingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).servingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (savedMealItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodRow,
                          $FoodsTable,
                          SavedMealItemRow,
                          $SavedMealItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._savedMealItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMealItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (recipesRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodRow,
                          $FoodsTable,
                          RecipeRow,
                          $RecipesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._recipesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(db, table, p0).recipesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodsTable,
      FoodRow,
      $$FoodsTableFilterComposer,
      $$FoodsTableOrderingComposer,
      $$FoodsTableAnnotationComposer,
      $$FoodsTableCreateCompanionBuilder,
      $$FoodsTableUpdateCompanionBuilder,
      (FoodRow, $$FoodsTableReferences),
      FoodRow,
      PrefetchHooks Function({
        bool foodLogEntriesRefs,
        bool servingsRefs,
        bool savedMealItemsRefs,
        bool recipesRefs,
      })
    >;
typedef $$MealSlotsTableCreateCompanionBuilder = MealSlotsCompanion Function({
  Value<int> id,
  required String name,
  required int position,
});
typedef $$MealSlotsTableUpdateCompanionBuilder = MealSlotsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
});

final class $$MealSlotsTableReferences
    extends BaseReferences<_$AppDatabase, $MealSlotsTable, MealSlot> {
  $$MealSlotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SkippedMealSlotsTable, List<SkippedMealSlotRow>>
  _skippedMealSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.skippedMealSlots,
    aliasName: 'meal_slots__id__skipped_meal_slots__slot',
  );

  $$SkippedMealSlotsTableProcessedTableManager get skippedMealSlotsRefs {
    final manager = $$SkippedMealSlotsTableTableManager(
      $_db,
      $_db.skippedMealSlots,
    ).filter((f) => f.slot.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _skippedMealSlotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodLogEntriesTable, List<FoodLogEntryRow>>
  _foodLogEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodLogEntries,
    aliasName: 'meal_slots__id__food_log_entries__slot',
  );

  $$FoodLogEntriesTableProcessedTableManager get foodLogEntriesRefs {
    final manager = $$FoodLogEntriesTableTableManager(
      $_db,
      $_db.foodLogEntries,
    ).filter((f) => f.slot.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodLogEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MealSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $MealSlotsTable> {
  $$MealSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> skippedMealSlotsRefs(
    Expression<bool> Function($$SkippedMealSlotsTableFilterComposer f) f,
  ) {
    final $$SkippedMealSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.skippedMealSlots,
      getReferencedColumn: (t) => t.slot,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SkippedMealSlotsTableFilterComposer(
            $db: $db,
            $table: $db.skippedMealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> foodLogEntriesRefs(
    Expression<bool> Function($$FoodLogEntriesTableFilterComposer f) f,
  ) {
    final $$FoodLogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.slot,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealSlotsTable> {
  $$MealSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealSlotsTable> {
  $$MealSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> skippedMealSlotsRefs<T extends Object>(
    Expression<T> Function($$SkippedMealSlotsTableAnnotationComposer a) f,
  ) {
    final $$SkippedMealSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.skippedMealSlots,
      getReferencedColumn: (t) => t.slot,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SkippedMealSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.skippedMealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> foodLogEntriesRefs<T extends Object>(
    Expression<T> Function($$FoodLogEntriesTableAnnotationComposer a) f,
  ) {
    final $$FoodLogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.slot,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealSlotsTable,
          MealSlot,
          $$MealSlotsTableFilterComposer,
          $$MealSlotsTableOrderingComposer,
          $$MealSlotsTableAnnotationComposer,
          $$MealSlotsTableCreateCompanionBuilder,
          $$MealSlotsTableUpdateCompanionBuilder,
          (MealSlot, $$MealSlotsTableReferences),
          MealSlot,
          PrefetchHooks Function({
            bool skippedMealSlotsRefs,
            bool foodLogEntriesRefs,
          })
        > {
  $$MealSlotsTableTableManager(_$AppDatabase db, $MealSlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> position = const Value.absent(),
          }) => MealSlotsCompanion(id: id, name: name, position: position),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int position,
              }) => MealSlotsCompanion.insert(
                id: id,
                name: name,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealSlotsTable, MealSlot>(table),
                  $$MealSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({skippedMealSlotsRefs = false, foodLogEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (skippedMealSlotsRefs) db.skippedMealSlots,
                    if (foodLogEntriesRefs) db.foodLogEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (skippedMealSlotsRefs)
                        await $_getPrefetchedDataByColumns<
                          MealSlot,
                          $MealSlotsTable,
                          SkippedMealSlotRow,
                          $SkippedMealSlotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MealSlotsTableReferences
                              ._skippedMealSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MealSlotsTableReferences(
                                db,
                                table,
                                p0,
                              ).skippedMealSlotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'slot',
                          typedResults: items,
                        ),
                      if (foodLogEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          MealSlot,
                          $MealSlotsTable,
                          FoodLogEntryRow,
                          $FoodLogEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MealSlotsTableReferences
                              ._foodLogEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MealSlotsTableReferences(
                                db,
                                table,
                                p0,
                              ).foodLogEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'slot',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MealSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealSlotsTable,
      MealSlot,
      $$MealSlotsTableFilterComposer,
      $$MealSlotsTableOrderingComposer,
      $$MealSlotsTableAnnotationComposer,
      $$MealSlotsTableCreateCompanionBuilder,
      $$MealSlotsTableUpdateCompanionBuilder,
      (MealSlot, $$MealSlotsTableReferences),
      MealSlot,
      PrefetchHooks Function({
        bool skippedMealSlotsRefs,
        bool foodLogEntriesRefs,
      })
    >;
typedef $$SkippedMealSlotsTableCreateCompanionBuilder =
    SkippedMealSlotsCompanion Function({
      required DateTime day,
      required int slot,
      Value<int> rowid,
    });
typedef $$SkippedMealSlotsTableUpdateCompanionBuilder =
    SkippedMealSlotsCompanion Function({
      Value<DateTime> day,
      Value<int> slot,
      Value<int> rowid,
    });

final class $$SkippedMealSlotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SkippedMealSlotsTable,
          SkippedMealSlotRow
        > {
  $$SkippedMealSlotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MealSlotsTable _slotTable(_$AppDatabase db) =>
      db.mealSlots.createAlias('skipped_meal_slots__slot__meal_slots__id');

  $$MealSlotsTableProcessedTableManager get slot {
    final $_column = $_itemColumn<int>('slot')!;

    final manager = $$MealSlotsTableTableManager(
      $_db,
      $_db.mealSlots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_slotTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SkippedMealSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $SkippedMealSlotsTable> {
  $$SkippedMealSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  $$MealSlotsTableFilterComposer get slot {
    final $$MealSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableFilterComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SkippedMealSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkippedMealSlotsTable> {
  $$SkippedMealSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  $$MealSlotsTableOrderingComposer get slot {
    final $$MealSlotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableOrderingComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SkippedMealSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkippedMealSlotsTable> {
  $$SkippedMealSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  $$MealSlotsTableAnnotationComposer get slot {
    final $$MealSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SkippedMealSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SkippedMealSlotsTable,
          SkippedMealSlotRow,
          $$SkippedMealSlotsTableFilterComposer,
          $$SkippedMealSlotsTableOrderingComposer,
          $$SkippedMealSlotsTableAnnotationComposer,
          $$SkippedMealSlotsTableCreateCompanionBuilder,
          $$SkippedMealSlotsTableUpdateCompanionBuilder,
          (SkippedMealSlotRow, $$SkippedMealSlotsTableReferences),
          SkippedMealSlotRow,
          PrefetchHooks Function({bool slot})
        > {
  $$SkippedMealSlotsTableTableManager(
    _$AppDatabase db,
    $SkippedMealSlotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkippedMealSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkippedMealSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkippedMealSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<DateTime> day = const Value.absent(),
            Value<int> slot = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SkippedMealSlotsCompanion(day: day, slot: slot, rowid: rowid),
          createCompanionCallback:
              ({
                required DateTime day,
                required int slot,
                Value<int> rowid = const Value.absent(),
              }) => SkippedMealSlotsCompanion.insert(
                day: day,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SkippedMealSlotsTable, SkippedMealSlotRow>(
                    table,
                  ),
                  $$SkippedMealSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({slot = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (slot) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.slot,
                        referencedTable: $$SkippedMealSlotsTableReferences
                            ._slotTable(db),
                        referencedColumn: $$SkippedMealSlotsTableReferences
                            ._slotTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SkippedMealSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SkippedMealSlotsTable,
      SkippedMealSlotRow,
      $$SkippedMealSlotsTableFilterComposer,
      $$SkippedMealSlotsTableOrderingComposer,
      $$SkippedMealSlotsTableAnnotationComposer,
      $$SkippedMealSlotsTableCreateCompanionBuilder,
      $$SkippedMealSlotsTableUpdateCompanionBuilder,
      (SkippedMealSlotRow, $$SkippedMealSlotsTableReferences),
      SkippedMealSlotRow,
      PrefetchHooks Function({bool slot})
    >;
typedef $$FoodLogEntriesTableCreateCompanionBuilder =
    FoodLogEntriesCompanion Function({
      Value<double?> energyKcal,
      Value<double?> proteinG,
      Value<double?> carbohydrateG,
      Value<double?> sugarG,
      Value<double?> fiberG,
      Value<double?> fatG,
      Value<double?> saturatedFatG,
      Value<double?> sodiumMg,
      Value<double?> cholesterolMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> phosphorusMg,
      Value<double?> ironMg,
      Value<double?> zincMg,
      Value<double?> copperMg,
      Value<double?> vitaminAUg,
      Value<double?> thiaminMg,
      Value<double?> riboflavinMg,
      Value<double?> niacinMg,
      Value<double?> vitaminCMg,
      Value<int> id,
      Value<int?> foodId,
      required String foodName,
      required FoodSource source,
      required double grams,
      required DateTime eatenAt,
      required int slot,
    });
typedef $$FoodLogEntriesTableUpdateCompanionBuilder =
    FoodLogEntriesCompanion Function({
      Value<double?> energyKcal,
      Value<double?> proteinG,
      Value<double?> carbohydrateG,
      Value<double?> sugarG,
      Value<double?> fiberG,
      Value<double?> fatG,
      Value<double?> saturatedFatG,
      Value<double?> sodiumMg,
      Value<double?> cholesterolMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> phosphorusMg,
      Value<double?> ironMg,
      Value<double?> zincMg,
      Value<double?> copperMg,
      Value<double?> vitaminAUg,
      Value<double?> thiaminMg,
      Value<double?> riboflavinMg,
      Value<double?> niacinMg,
      Value<double?> vitaminCMg,
      Value<int> id,
      Value<int?> foodId,
      Value<String> foodName,
      Value<FoodSource> source,
      Value<double> grams,
      Value<DateTime> eatenAt,
      Value<int> slot,
    });

final class $$FoodLogEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $FoodLogEntriesTable, FoodLogEntryRow> {
  $$FoodLogEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('food_log_entries__food_id__foods__id');

  $$FoodsTableProcessedTableManager? get foodId {
    final $_column = $_itemColumn<int>('food_id');
    if ($_column == null) return null;
    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MealSlotsTable _slotTable(_$AppDatabase db) =>
      db.mealSlots.createAlias('food_log_entries__slot__meal_slots__id');

  $$MealSlotsTableProcessedTableManager get slot {
    final $_column = $_itemColumn<int>('slot')!;

    final manager = $$MealSlotsTableTableManager(
      $_db,
      $_db.mealSlots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_slotTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntryServingsTable, List<EntryServingRow>>
  _entryServingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entryServings,
    aliasName: 'food_log_entries__id__entry_servings__entry_id',
  );

  $$EntryServingsTableProcessedTableManager get entryServingsRefs {
    final manager = $$EntryServingsTableTableManager(
      $_db,
      $_db.entryServings,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entryServingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodLogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodLogEntriesTable> {
  $$FoodLogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugarG => $composableBuilder(
    column: $table.sugarG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get copperMg => $composableBuilder(
    column: $table.copperMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thiaminMg => $composableBuilder(
    column: $table.thiaminMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get niacinMg => $composableBuilder(
    column: $table.niacinMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FoodSource, FoodSource, int> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eatenAt => $composableBuilder(
    column: $table.eatenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealSlotsTableFilterComposer get slot {
    final $$MealSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableFilterComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entryServingsRefs(
    Expression<bool> Function($$EntryServingsTableFilterComposer f) f,
  ) {
    final $$EntryServingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entryServings,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntryServingsTableFilterComposer(
            $db: $db,
            $table: $db.entryServings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodLogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodLogEntriesTable> {
  $$FoodLogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugarG => $composableBuilder(
    column: $table.sugarG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zincMg => $composableBuilder(
    column: $table.zincMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get copperMg => $composableBuilder(
    column: $table.copperMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thiaminMg => $composableBuilder(
    column: $table.thiaminMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get niacinMg => $composableBuilder(
    column: $table.niacinMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodName => $composableBuilder(
    column: $table.foodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eatenAt => $composableBuilder(
    column: $table.eatenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealSlotsTableOrderingComposer get slot {
    final $$MealSlotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableOrderingComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodLogEntriesTable> {
  $$FoodLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get energyKcal => $composableBuilder(
    column: $table.energyKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbohydrateG => $composableBuilder(
    column: $table.carbohydrateG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sugarG =>
      $composableBuilder(column: $table.sugarG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get saturatedFatG => $composableBuilder(
    column: $table.saturatedFatG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get cholesterolMg => $composableBuilder(
    column: $table.cholesterolMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get phosphorusMg => $composableBuilder(
    column: $table.phosphorusMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get zincMg =>
      $composableBuilder(column: $table.zincMg, builder: (column) => column);

  GeneratedColumn<double> get copperMg =>
      $composableBuilder(column: $table.copperMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get thiaminMg =>
      $composableBuilder(column: $table.thiaminMg, builder: (column) => column);

  GeneratedColumn<double> get riboflavinMg => $composableBuilder(
    column: $table.riboflavinMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get niacinMg =>
      $composableBuilder(column: $table.niacinMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get foodName =>
      $composableBuilder(column: $table.foodName, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodSource, int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<DateTime> get eatenAt =>
      $composableBuilder(column: $table.eatenAt, builder: (column) => column);

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealSlotsTableAnnotationComposer get slot {
    final $$MealSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slot,
      referencedTable: $db.mealSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entryServingsRefs<T extends Object>(
    Expression<T> Function($$EntryServingsTableAnnotationComposer a) f,
  ) {
    final $$EntryServingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entryServings,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntryServingsTableAnnotationComposer(
            $db: $db,
            $table: $db.entryServings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodLogEntriesTable,
          FoodLogEntryRow,
          $$FoodLogEntriesTableFilterComposer,
          $$FoodLogEntriesTableOrderingComposer,
          $$FoodLogEntriesTableAnnotationComposer,
          $$FoodLogEntriesTableCreateCompanionBuilder,
          $$FoodLogEntriesTableUpdateCompanionBuilder,
          (FoodLogEntryRow, $$FoodLogEntriesTableReferences),
          FoodLogEntryRow,
          PrefetchHooks Function({
            bool foodId,
            bool slot,
            bool entryServingsRefs,
          })
        > {
  $$FoodLogEntriesTableTableManager(
    _$AppDatabase db,
    $FoodLogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbohydrateG = const Value.absent(),
                Value<double?> sugarG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> phosphorusMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> copperMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> thiaminMg = const Value.absent(),
                Value<double?> riboflavinMg = const Value.absent(),
                Value<double?> niacinMg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> foodId = const Value.absent(),
                Value<String> foodName = const Value.absent(),
                Value<FoodSource> source = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<DateTime> eatenAt = const Value.absent(),
                Value<int> slot = const Value.absent(),
              }) => FoodLogEntriesCompanion(
                energyKcal: energyKcal,
                proteinG: proteinG,
                carbohydrateG: carbohydrateG,
                sugarG: sugarG,
                fiberG: fiberG,
                fatG: fatG,
                saturatedFatG: saturatedFatG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                phosphorusMg: phosphorusMg,
                ironMg: ironMg,
                zincMg: zincMg,
                copperMg: copperMg,
                vitaminAUg: vitaminAUg,
                thiaminMg: thiaminMg,
                riboflavinMg: riboflavinMg,
                niacinMg: niacinMg,
                vitaminCMg: vitaminCMg,
                id: id,
                foodId: foodId,
                foodName: foodName,
                source: source,
                grams: grams,
                eatenAt: eatenAt,
                slot: slot,
              ),
          createCompanionCallback:
              ({
                Value<double?> energyKcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbohydrateG = const Value.absent(),
                Value<double?> sugarG = const Value.absent(),
                Value<double?> fiberG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> saturatedFatG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> cholesterolMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> phosphorusMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> zincMg = const Value.absent(),
                Value<double?> copperMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> thiaminMg = const Value.absent(),
                Value<double?> riboflavinMg = const Value.absent(),
                Value<double?> niacinMg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> foodId = const Value.absent(),
                required String foodName,
                required FoodSource source,
                required double grams,
                required DateTime eatenAt,
                required int slot,
              }) => FoodLogEntriesCompanion.insert(
                energyKcal: energyKcal,
                proteinG: proteinG,
                carbohydrateG: carbohydrateG,
                sugarG: sugarG,
                fiberG: fiberG,
                fatG: fatG,
                saturatedFatG: saturatedFatG,
                sodiumMg: sodiumMg,
                cholesterolMg: cholesterolMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                phosphorusMg: phosphorusMg,
                ironMg: ironMg,
                zincMg: zincMg,
                copperMg: copperMg,
                vitaminAUg: vitaminAUg,
                thiaminMg: thiaminMg,
                riboflavinMg: riboflavinMg,
                niacinMg: niacinMg,
                vitaminCMg: vitaminCMg,
                id: id,
                foodId: foodId,
                foodName: foodName,
                source: source,
                grams: grams,
                eatenAt: eatenAt,
                slot: slot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodLogEntriesTable, FoodLogEntryRow>(table),
                  $$FoodLogEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({foodId = false, slot = false, entryServingsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (entryServingsRefs) db.entryServings,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (foodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.foodId,
                            referencedTable: $$FoodLogEntriesTableReferences
                                ._foodIdTable(db),
                            referencedColumn: $$FoodLogEntriesTableReferences
                                ._foodIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (slot) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.slot,
                            referencedTable: $$FoodLogEntriesTableReferences
                                ._slotTable(db),
                            referencedColumn: $$FoodLogEntriesTableReferences
                                ._slotTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (entryServingsRefs)
                        await $_getPrefetchedDataByColumns<
                          FoodLogEntryRow,
                          $FoodLogEntriesTable,
                          EntryServingRow,
                          $EntryServingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodLogEntriesTableReferences
                              ._entryServingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodLogEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).entryServingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoodLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodLogEntriesTable,
      FoodLogEntryRow,
      $$FoodLogEntriesTableFilterComposer,
      $$FoodLogEntriesTableOrderingComposer,
      $$FoodLogEntriesTableAnnotationComposer,
      $$FoodLogEntriesTableCreateCompanionBuilder,
      $$FoodLogEntriesTableUpdateCompanionBuilder,
      (FoodLogEntryRow, $$FoodLogEntriesTableReferences),
      FoodLogEntryRow,
      PrefetchHooks Function({bool foodId, bool slot, bool entryServingsRefs})
    >;
typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  Value<String?> sourceId,
  required String name,
  required ExerciseType type,
  Value<String?> equipment,
  required List<String> primaryMuscles,
  required List<String> secondaryMuscles,
  required List<String> instructions,
  required List<String> images,
  Value<int?> restSeconds,
  Value<double?> met,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<int> id,
  Value<String?> sourceId,
  Value<String> name,
  Value<ExerciseType> type,
  Value<String?> equipment,
  Value<List<String>> primaryMuscles,
  Value<List<String>> secondaryMuscles,
  Value<List<String>> instructions,
  Value<List<String>> images,
  Value<int?> restSeconds,
  Value<double?> met,
});

final class $$ExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $ExercisesTable, Exercise> {
  $$ExercisesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExerciseRow>>
  _workoutExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutExercises,
    aliasName: 'exercises__id__workout_exercises__exercise_id',
  );

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoutineExercisesTable, List<RoutineExerciseRow>>
  _routineExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineExercises,
    aliasName: 'exercises__id__routine_exercises__exercise_id',
  );

  $$RoutineExercisesTableProcessedTableManager get routineExercisesRefs {
    final manager = $$RoutineExercisesTableTableManager(
      $_db,
      $_db.routineExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseType, ExerciseType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get primaryMuscles => $composableBuilder(
    column: $table.primaryMuscles,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutExercisesRefs(
    Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routineExercisesRefs(
    Expression<bool> Function($$RoutineExercisesTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableFilterComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMuscles => $composableBuilder(
    column: $table.primaryMuscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExerciseType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get primaryMuscles =>
      $composableBuilder(
        column: $table.primaryMuscles,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get secondaryMuscles =>
      $composableBuilder(
        column: $table.secondaryMuscles,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get instructions =>
      $composableBuilder(
        column: $table.instructions,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get images =>
      $composableBuilder(column: $table.images, builder: (column) => column);

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get met =>
      $composableBuilder(column: $table.met, builder: (column) => column);

  Expression<T> workoutExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routineExercisesRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTable,
          Exercise,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Exercise, $$ExercisesTableReferences),
          Exercise,
          PrefetchHooks Function({
            bool workoutExercisesRefs,
            bool routineExercisesRefs,
          })
        > {
  $$ExercisesTableTableManager(_$AppDatabase db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ExerciseType> type = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<List<String>> primaryMuscles = const Value.absent(),
                Value<List<String>> secondaryMuscles = const Value.absent(),
                Value<List<String>> instructions = const Value.absent(),
                Value<List<String>> images = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> met = const Value.absent(),
              }) => ExercisesCompanion(
                id: id,
                sourceId: sourceId,
                name: name,
                type: type,
                equipment: equipment,
                primaryMuscles: primaryMuscles,
                secondaryMuscles: secondaryMuscles,
                instructions: instructions,
                images: images,
                restSeconds: restSeconds,
                met: met,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                required String name,
                required ExerciseType type,
                Value<String?> equipment = const Value.absent(),
                required List<String> primaryMuscles,
                required List<String> secondaryMuscles,
                required List<String> instructions,
                required List<String> images,
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> met = const Value.absent(),
              }) => ExercisesCompanion.insert(
                id: id,
                sourceId: sourceId,
                name: name,
                type: type,
                equipment: equipment,
                primaryMuscles: primaryMuscles,
                secondaryMuscles: secondaryMuscles,
                instructions: instructions,
                images: images,
                restSeconds: restSeconds,
                met: met,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Exercise>(table),
                  $$ExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workoutExercisesRefs = false, routineExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutExercisesRefs) db.workoutExercises,
                    if (routineExercisesRefs) db.routineExercises,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          WorkoutExerciseRow,
                          $WorkoutExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._workoutExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (routineExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          RoutineExerciseRow,
                          $RoutineExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._routineExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTable,
      Exercise,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Exercise, $$ExercisesTableReferences),
      Exercise,
      PrefetchHooks Function({
        bool workoutExercisesRefs,
        bool routineExercisesRefs,
      })
    >;
typedef $$ServingsTableCreateCompanionBuilder = ServingsCompanion Function({
  Value<int> id,
  required int foodId,
  required String name,
  required double grams,
  required bool weighed,
});
typedef $$ServingsTableUpdateCompanionBuilder = ServingsCompanion Function({
  Value<int> id,
  Value<int> foodId,
  Value<String> name,
  Value<double> grams,
  Value<bool> weighed,
});

final class $$ServingsTableReferences
    extends BaseReferences<_$AppDatabase, $ServingsTable, ServingRow> {
  $$ServingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('servings__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<int>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ServingsTableFilterComposer
    extends Composer<_$AppDatabase, $ServingsTable> {
  $$ServingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weighed => $composableBuilder(
    column: $table.weighed,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServingsTable> {
  $$ServingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weighed => $composableBuilder(
    column: $table.weighed,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServingsTable> {
  $$ServingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<bool> get weighed =>
      $composableBuilder(column: $table.weighed, builder: (column) => column);

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServingsTable,
          ServingRow,
          $$ServingsTableFilterComposer,
          $$ServingsTableOrderingComposer,
          $$ServingsTableAnnotationComposer,
          $$ServingsTableCreateCompanionBuilder,
          $$ServingsTableUpdateCompanionBuilder,
          (ServingRow, $$ServingsTableReferences),
          ServingRow,
          PrefetchHooks Function({bool foodId})
        > {
  $$ServingsTableTableManager(_$AppDatabase db, $ServingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> foodId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<bool> weighed = const Value.absent(),
              }) => ServingsCompanion(
                id: id,
                foodId: foodId,
                name: name,
                grams: grams,
                weighed: weighed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int foodId,
                required String name,
                required double grams,
                required bool weighed,
              }) => ServingsCompanion.insert(
                id: id,
                foodId: foodId,
                name: name,
                grams: grams,
                weighed: weighed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServingsTable, ServingRow>(table),
                  $$ServingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$ServingsTableReferences._foodIdTable(
                          db,
                        ),
                        referencedColumn: $$ServingsTableReferences
                            ._foodIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ServingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServingsTable,
      ServingRow,
      $$ServingsTableFilterComposer,
      $$ServingsTableOrderingComposer,
      $$ServingsTableAnnotationComposer,
      $$ServingsTableCreateCompanionBuilder,
      $$ServingsTableUpdateCompanionBuilder,
      (ServingRow, $$ServingsTableReferences),
      ServingRow,
      PrefetchHooks Function({bool foodId})
    >;
typedef $$EntryServingsTableCreateCompanionBuilder =
    EntryServingsCompanion Function({
      Value<int> entryId,
      required String name,
      required double count,
      required bool weighed,
    });
typedef $$EntryServingsTableUpdateCompanionBuilder =
    EntryServingsCompanion Function({
      Value<int> entryId,
      Value<String> name,
      Value<double> count,
      Value<bool> weighed,
    });

final class $$EntryServingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $EntryServingsTable, EntryServingRow> {
  $$EntryServingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodLogEntriesTable _entryIdTable(_$AppDatabase db) => db
      .foodLogEntries
      .createAlias('entry_servings__entry_id__food_log_entries__id');

  $$FoodLogEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<int>('entry_id')!;

    final manager = $$FoodLogEntriesTableTableManager(
      $_db,
      $_db.foodLogEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntryServingsTableFilterComposer
    extends Composer<_$AppDatabase, $EntryServingsTable> {
  $$EntryServingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weighed => $composableBuilder(
    column: $table.weighed,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodLogEntriesTableFilterComposer get entryId {
    final $$FoodLogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntryServingsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntryServingsTable> {
  $$EntryServingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weighed => $composableBuilder(
    column: $table.weighed,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodLogEntriesTableOrderingComposer get entryId {
    final $$FoodLogEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntryServingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntryServingsTable> {
  $$EntryServingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<bool> get weighed =>
      $composableBuilder(column: $table.weighed, builder: (column) => column);

  $$FoodLogEntriesTableAnnotationComposer get entryId {
    final $$FoodLogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.foodLogEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodLogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.foodLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntryServingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntryServingsTable,
          EntryServingRow,
          $$EntryServingsTableFilterComposer,
          $$EntryServingsTableOrderingComposer,
          $$EntryServingsTableAnnotationComposer,
          $$EntryServingsTableCreateCompanionBuilder,
          $$EntryServingsTableUpdateCompanionBuilder,
          (EntryServingRow, $$EntryServingsTableReferences),
          EntryServingRow,
          PrefetchHooks Function({bool entryId})
        > {
  $$EntryServingsTableTableManager(_$AppDatabase db, $EntryServingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntryServingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntryServingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntryServingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> entryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> count = const Value.absent(),
                Value<bool> weighed = const Value.absent(),
              }) => EntryServingsCompanion(
                entryId: entryId,
                name: name,
                count: count,
                weighed: weighed,
              ),
          createCompanionCallback:
              ({
                Value<int> entryId = const Value.absent(),
                required String name,
                required double count,
                required bool weighed,
              }) => EntryServingsCompanion.insert(
                entryId: entryId,
                name: name,
                count: count,
                weighed: weighed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntryServingsTable, EntryServingRow>(table),
                  $$EntryServingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (entryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.entryId,
                        referencedTable: $$EntryServingsTableReferences
                            ._entryIdTable(db),
                        referencedColumn: $$EntryServingsTableReferences
                            ._entryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntryServingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntryServingsTable,
      EntryServingRow,
      $$EntryServingsTableFilterComposer,
      $$EntryServingsTableOrderingComposer,
      $$EntryServingsTableAnnotationComposer,
      $$EntryServingsTableCreateCompanionBuilder,
      $$EntryServingsTableUpdateCompanionBuilder,
      (EntryServingRow, $$EntryServingsTableReferences),
      EntryServingRow,
      PrefetchHooks Function({bool entryId})
    >;
typedef $$TargetOverridesTableCreateCompanionBuilder =
    TargetOverridesCompanion Function({
      Value<int> id,
      Value<int?> kcal,
      Value<int?> proteinG,
      Value<int?> fatG,
      Value<int?> carbsG,
    });
typedef $$TargetOverridesTableUpdateCompanionBuilder =
    TargetOverridesCompanion Function({
      Value<int> id,
      Value<int?> kcal,
      Value<int?> proteinG,
      Value<int?> fatG,
      Value<int?> carbsG,
    });

class $$TargetOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $TargetOverridesTable> {
  $$TargetOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TargetOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $TargetOverridesTable> {
  $$TargetOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TargetOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TargetOverridesTable> {
  $$TargetOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<int> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<int> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);
}

class $$TargetOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TargetOverridesTable,
          TargetOverrideRow,
          $$TargetOverridesTableFilterComposer,
          $$TargetOverridesTableOrderingComposer,
          $$TargetOverridesTableAnnotationComposer,
          $$TargetOverridesTableCreateCompanionBuilder,
          $$TargetOverridesTableUpdateCompanionBuilder,
          (
            TargetOverrideRow,
            BaseReferences<
              _$AppDatabase,
              $TargetOverridesTable,
              TargetOverrideRow
            >,
          ),
          TargetOverrideRow,
          PrefetchHooks Function()
        > {
  $$TargetOverridesTableTableManager(
    _$AppDatabase db,
    $TargetOverridesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetOverridesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetOverridesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetOverridesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<int?> proteinG = const Value.absent(),
                Value<int?> fatG = const Value.absent(),
                Value<int?> carbsG = const Value.absent(),
              }) => TargetOverridesCompanion(
                id: id,
                kcal: kcal,
                proteinG: proteinG,
                fatG: fatG,
                carbsG: carbsG,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<int?> proteinG = const Value.absent(),
                Value<int?> fatG = const Value.absent(),
                Value<int?> carbsG = const Value.absent(),
              }) => TargetOverridesCompanion.insert(
                id: id,
                kcal: kcal,
                proteinG: proteinG,
                fatG: fatG,
                carbsG: carbsG,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TargetOverridesTable, TargetOverrideRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TargetOverridesTable,
                    TargetOverrideRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TargetOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TargetOverridesTable,
      TargetOverrideRow,
      $$TargetOverridesTableFilterComposer,
      $$TargetOverridesTableOrderingComposer,
      $$TargetOverridesTableAnnotationComposer,
      $$TargetOverridesTableCreateCompanionBuilder,
      $$TargetOverridesTableUpdateCompanionBuilder,
      (
        TargetOverrideRow,
        BaseReferences<_$AppDatabase, $TargetOverridesTable, TargetOverrideRow>,
      ),
      TargetOverrideRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutsTableCreateCompanionBuilder = WorkoutsCompanion Function({
  Value<int> id,
  required DateTime startedAt,
  Value<int?> durationSeconds,
  Value<double?> caloriesBurntOverride,
  Value<String?> name,
});
typedef $$WorkoutsTableUpdateCompanionBuilder = WorkoutsCompanion Function({
  Value<int> id,
  Value<DateTime> startedAt,
  Value<int?> durationSeconds,
  Value<double?> caloriesBurntOverride,
  Value<String?> name,
});

final class $$WorkoutsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutsTable, WorkoutRow> {
  $$WorkoutsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExerciseRow>>
  _workoutExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutExercises,
    aliasName: 'workouts__id__workout_exercises__workout_id',
  );

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesBurntOverride => $composableBuilder(
    column: $table.caloriesBurntOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutExercisesRefs(
    Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesBurntOverride => $composableBuilder(
    column: $table.caloriesBurntOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesBurntOverride => $composableBuilder(
    column: $table.caloriesBurntOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> workoutExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutsTable,
          WorkoutRow,
          $$WorkoutsTableFilterComposer,
          $$WorkoutsTableOrderingComposer,
          $$WorkoutsTableAnnotationComposer,
          $$WorkoutsTableCreateCompanionBuilder,
          $$WorkoutsTableUpdateCompanionBuilder,
          (WorkoutRow, $$WorkoutsTableReferences),
          WorkoutRow,
          PrefetchHooks Function({bool workoutExercisesRefs})
        > {
  $$WorkoutsTableTableManager(_$AppDatabase db, $WorkoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> caloriesBurntOverride = const Value.absent(),
                Value<String?> name = const Value.absent(),
              }) => WorkoutsCompanion(
                id: id,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                caloriesBurntOverride: caloriesBurntOverride,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> caloriesBurntOverride = const Value.absent(),
                Value<String?> name = const Value.absent(),
              }) => WorkoutsCompanion.insert(
                id: id,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                caloriesBurntOverride: caloriesBurntOverride,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutsTable, WorkoutRow>(table),
                  $$WorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutExercisesRefs) db.workoutExercises,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutExercisesRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutRow,
                      $WorkoutsTable,
                      WorkoutExerciseRow,
                      $WorkoutExercisesTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutsTableReferences
                          ._workoutExercisesRefsTable(db),
                      managerFromTypedResult: (p0) => $$WorkoutsTableReferences(
                        db,
                        table,
                        p0,
                      ).workoutExercisesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'workout_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutsTable,
      WorkoutRow,
      $$WorkoutsTableFilterComposer,
      $$WorkoutsTableOrderingComposer,
      $$WorkoutsTableAnnotationComposer,
      $$WorkoutsTableCreateCompanionBuilder,
      $$WorkoutsTableUpdateCompanionBuilder,
      (WorkoutRow, $$WorkoutsTableReferences),
      WorkoutRow,
      PrefetchHooks Function({bool workoutExercisesRefs})
    >;
typedef $$WorkoutExercisesTableCreateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      required int workoutId,
      required int exerciseId,
      required int position,
      Value<int?> supersetGroup,
      Value<String?> note,
      Value<int?> restSeconds,
    });
typedef $$WorkoutExercisesTableUpdateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      Value<int> workoutId,
      Value<int> exerciseId,
      Value<int> position,
      Value<int?> supersetGroup,
      Value<String?> note,
      Value<int?> restSeconds,
    });

final class $$WorkoutExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow
        > {
  $$WorkoutExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('workout_exercises__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('workout_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkoutSetsTable, List<WorkoutSet>>
  _workoutSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSets,
    aliasName: 'workout_exercises__id__workout_sets__workout_exercise_id',
  );

  $$WorkoutSetsTableProcessedTableManager get workoutSetsRefs {
    final manager = $$WorkoutSetsTableTableManager(
      $_db,
      $_db.workoutSets,
    ).filter((f) => f.workoutExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get supersetGroup => $composableBuilder(
    column: $table.supersetGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workoutSetsRefs(
    Expression<bool> Function($$WorkoutSetsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get supersetGroup => $composableBuilder(
    column: $table.supersetGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get supersetGroup => $composableBuilder(
    column: $table.supersetGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workoutSetsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow,
          $$WorkoutExercisesTableFilterComposer,
          $$WorkoutExercisesTableOrderingComposer,
          $$WorkoutExercisesTableAnnotationComposer,
          $$WorkoutExercisesTableCreateCompanionBuilder,
          $$WorkoutExercisesTableUpdateCompanionBuilder,
          (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
          WorkoutExerciseRow,
          PrefetchHooks Function({
            bool workoutId,
            bool exerciseId,
            bool workoutSetsRefs,
          })
        > {
  $$WorkoutExercisesTableTableManager(
    _$AppDatabase db,
    $WorkoutExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> supersetGroup = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
              }) => WorkoutExercisesCompanion(
                id: id,
                workoutId: workoutId,
                exerciseId: exerciseId,
                position: position,
                supersetGroup: supersetGroup,
                note: note,
                restSeconds: restSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int workoutId,
                required int exerciseId,
                required int position,
                Value<int?> supersetGroup = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
              }) => WorkoutExercisesCompanion.insert(
                id: id,
                workoutId: workoutId,
                exerciseId: exerciseId,
                position: position,
                supersetGroup: supersetGroup,
                note: note,
                restSeconds: restSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutExercisesTable, WorkoutExerciseRow>(
                    table,
                  ),
                  $$WorkoutExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                workoutId = false,
                exerciseId = false,
                workoutSetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutSetsRefs) db.workoutSets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (workoutId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.workoutId,
                            referencedTable: $$WorkoutExercisesTableReferences
                                ._workoutIdTable(db),
                            referencedColumn: $$WorkoutExercisesTableReferences
                                ._workoutIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$WorkoutExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$WorkoutExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutExerciseRow,
                          $WorkoutExercisesTable,
                          WorkoutSet,
                          $WorkoutSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutExercisesTableReferences
                              ._workoutSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutExercisesTable,
      WorkoutExerciseRow,
      $$WorkoutExercisesTableFilterComposer,
      $$WorkoutExercisesTableOrderingComposer,
      $$WorkoutExercisesTableAnnotationComposer,
      $$WorkoutExercisesTableCreateCompanionBuilder,
      $$WorkoutExercisesTableUpdateCompanionBuilder,
      (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
      WorkoutExerciseRow,
      PrefetchHooks Function({
        bool workoutId,
        bool exerciseId,
        bool workoutSetsRefs,
      })
    >;
typedef $$WorkoutSetsTableCreateCompanionBuilder =
    WorkoutSetsCompanion Function({
      Value<int> id,
      required int workoutExerciseId,
      required SetType type,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> durationSeconds,
      Value<double?> distanceKm,
      Value<int?> targetMinReps,
      Value<int?> targetMaxReps,
      Value<bool> done,
    });
typedef $$WorkoutSetsTableUpdateCompanionBuilder =
    WorkoutSetsCompanion Function({
      Value<int> id,
      Value<int> workoutExerciseId,
      Value<SetType> type,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> durationSeconds,
      Value<double?> distanceKm,
      Value<int?> targetMinReps,
      Value<int?> targetMaxReps,
      Value<bool> done,
    });

final class $$WorkoutSetsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutSetsTable, WorkoutSet> {
  $$WorkoutSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutExercisesTable _workoutExerciseIdTable(_$AppDatabase db) => db
      .workoutExercises
      .createAlias('workout_sets__workout_exercise_id__workout_exercises__id');

  $$WorkoutExercisesTableProcessedTableManager get workoutExerciseId {
    final $_column = $_itemColumn<int>('workout_exercise_id')!;

    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSetsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SetType, SetType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinReps => $composableBuilder(
    column: $table.targetMinReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMaxReps => $composableBuilder(
    column: $table.targetMaxReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutExercisesTableFilterComposer get workoutExerciseId {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinReps => $composableBuilder(
    column: $table.targetMinReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMaxReps => $composableBuilder(
    column: $table.targetMaxReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutExercisesTableOrderingComposer get workoutExerciseId {
    final $$WorkoutExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SetType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetMinReps => $composableBuilder(
    column: $table.targetMinReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetMaxReps => $composableBuilder(
    column: $table.targetMaxReps,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  $$WorkoutExercisesTableAnnotationComposer get workoutExerciseId {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetsTable,
          WorkoutSet,
          $$WorkoutSetsTableFilterComposer,
          $$WorkoutSetsTableOrderingComposer,
          $$WorkoutSetsTableAnnotationComposer,
          $$WorkoutSetsTableCreateCompanionBuilder,
          $$WorkoutSetsTableUpdateCompanionBuilder,
          (WorkoutSet, $$WorkoutSetsTableReferences),
          WorkoutSet,
          PrefetchHooks Function({bool workoutExerciseId})
        > {
  $$WorkoutSetsTableTableManager(_$AppDatabase db, $WorkoutSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> workoutExerciseId = const Value.absent(),
                Value<SetType> type = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                Value<int?> targetMinReps = const Value.absent(),
                Value<int?> targetMaxReps = const Value.absent(),
                Value<bool> done = const Value.absent(),
              }) => WorkoutSetsCompanion(
                id: id,
                workoutExerciseId: workoutExerciseId,
                type: type,
                weightKg: weightKg,
                reps: reps,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
                targetMinReps: targetMinReps,
                targetMaxReps: targetMaxReps,
                done: done,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int workoutExerciseId,
                required SetType type,
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                Value<int?> targetMinReps = const Value.absent(),
                Value<int?> targetMaxReps = const Value.absent(),
                Value<bool> done = const Value.absent(),
              }) => WorkoutSetsCompanion.insert(
                id: id,
                workoutExerciseId: workoutExerciseId,
                type: type,
                weightKg: weightKg,
                reps: reps,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
                targetMinReps: targetMinReps,
                targetMaxReps: targetMaxReps,
                done: done,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetsTable, WorkoutSet>(table),
                  $$WorkoutSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutExerciseId,
                        referencedTable: $$WorkoutSetsTableReferences
                            ._workoutExerciseIdTable(db),
                        referencedColumn: $$WorkoutSetsTableReferences
                            ._workoutExerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetsTable,
      WorkoutSet,
      $$WorkoutSetsTableFilterComposer,
      $$WorkoutSetsTableOrderingComposer,
      $$WorkoutSetsTableAnnotationComposer,
      $$WorkoutSetsTableCreateCompanionBuilder,
      $$WorkoutSetsTableUpdateCompanionBuilder,
      (WorkoutSet, $$WorkoutSetsTableReferences),
      WorkoutSet,
      PrefetchHooks Function({bool workoutExerciseId})
    >;
typedef $$SavedMealsTableCreateCompanionBuilder = SavedMealsCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$SavedMealsTableUpdateCompanionBuilder = SavedMealsCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$SavedMealsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMealsTable, SavedMealRow> {
  $$SavedMealsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItemRow>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'saved_meals__id__saved_meal_items__meal_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.mealId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavedMealsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.mealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedMealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.mealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealsTable,
          SavedMealRow,
          $$SavedMealsTableFilterComposer,
          $$SavedMealsTableOrderingComposer,
          $$SavedMealsTableAnnotationComposer,
          $$SavedMealsTableCreateCompanionBuilder,
          $$SavedMealsTableUpdateCompanionBuilder,
          (SavedMealRow, $$SavedMealsTableReferences),
          SavedMealRow,
          PrefetchHooks Function({bool savedMealItemsRefs})
        > {
  $$SavedMealsTableTableManager(_$AppDatabase db, $SavedMealsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => SavedMealsCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => SavedMealsCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealsTable, SavedMealRow>(table),
                  $$SavedMealsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({savedMealItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (savedMealItemsRefs) db.savedMealItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (savedMealItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      SavedMealRow,
                      $SavedMealsTable,
                      SavedMealItemRow,
                      $SavedMealItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SavedMealsTableReferences
                          ._savedMealItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SavedMealsTableReferences(
                            db,
                            table,
                            p0,
                          ).savedMealItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'meal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SavedMealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealsTable,
      SavedMealRow,
      $$SavedMealsTableFilterComposer,
      $$SavedMealsTableOrderingComposer,
      $$SavedMealsTableAnnotationComposer,
      $$SavedMealsTableCreateCompanionBuilder,
      $$SavedMealsTableUpdateCompanionBuilder,
      (SavedMealRow, $$SavedMealsTableReferences),
      SavedMealRow,
      PrefetchHooks Function({bool savedMealItemsRefs})
    >;
typedef $$SavedMealItemsTableCreateCompanionBuilder =
    SavedMealItemsCompanion Function({
      Value<int> id,
      required int mealId,
      required int foodId,
      required double grams,
    });
typedef $$SavedMealItemsTableUpdateCompanionBuilder =
    SavedMealItemsCompanion Function({
      Value<int> id,
      Value<int> mealId,
      Value<int> foodId,
      Value<double> grams,
    });

final class $$SavedMealItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SavedMealItemsTable, SavedMealItemRow> {
  $$SavedMealItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavedMealsTable _mealIdTable(_$AppDatabase db) =>
      db.savedMeals.createAlias('saved_meal_items__meal_id__saved_meals__id');

  $$SavedMealsTableProcessedTableManager get mealId {
    final $_column = $_itemColumn<int>('meal_id')!;

    final manager = $$SavedMealsTableTableManager(
      $_db,
      $_db.savedMeals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('saved_meal_items__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<int>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedMealItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedMealsTableFilterComposer get mealId {
    final $$SavedMealsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableFilterComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedMealsTableOrderingComposer get mealId {
    final $$SavedMealsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableOrderingComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  $$SavedMealsTableAnnotationComposer get mealId {
    final $$SavedMealsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealItemsTable,
          SavedMealItemRow,
          $$SavedMealItemsTableFilterComposer,
          $$SavedMealItemsTableOrderingComposer,
          $$SavedMealItemsTableAnnotationComposer,
          $$SavedMealItemsTableCreateCompanionBuilder,
          $$SavedMealItemsTableUpdateCompanionBuilder,
          (SavedMealItemRow, $$SavedMealItemsTableReferences),
          SavedMealItemRow,
          PrefetchHooks Function({bool mealId, bool foodId})
        > {
  $$SavedMealItemsTableTableManager(
    _$AppDatabase db,
    $SavedMealItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mealId = const Value.absent(),
                Value<int> foodId = const Value.absent(),
                Value<double> grams = const Value.absent(),
              }) => SavedMealItemsCompanion(
                id: id,
                mealId: mealId,
                foodId: foodId,
                grams: grams,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mealId,
                required int foodId,
                required double grams,
              }) => SavedMealItemsCompanion.insert(
                id: id,
                mealId: mealId,
                foodId: foodId,
                grams: grams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealItemsTable, SavedMealItemRow>(table),
                  $$SavedMealItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealId = false, foodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (mealId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mealId,
                        referencedTable: $$SavedMealItemsTableReferences
                            ._mealIdTable(db),
                        referencedColumn: $$SavedMealItemsTableReferences
                            ._mealIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$SavedMealItemsTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$SavedMealItemsTableReferences
                            ._foodIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavedMealItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealItemsTable,
      SavedMealItemRow,
      $$SavedMealItemsTableFilterComposer,
      $$SavedMealItemsTableOrderingComposer,
      $$SavedMealItemsTableAnnotationComposer,
      $$SavedMealItemsTableCreateCompanionBuilder,
      $$SavedMealItemsTableUpdateCompanionBuilder,
      (SavedMealItemRow, $$SavedMealItemsTableReferences),
      SavedMealItemRow,
      PrefetchHooks Function({bool mealId, bool foodId})
    >;
typedef $$RecipesTableCreateCompanionBuilder = RecipesCompanion Function({
  Value<int> foodId,
  required double cookedGrams,
});
typedef $$RecipesTableUpdateCompanionBuilder = RecipesCompanion Function({
  Value<int> foodId,
  Value<double> cookedGrams,
});

final class $$RecipesTableReferences
    extends BaseReferences<_$AppDatabase, $RecipesTable, RecipeRow> {
  $$RecipesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('recipes__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<int>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get cookedGrams => $composableBuilder(
    column: $table.cookedGrams,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get cookedGrams => $composableBuilder(
    column: $table.cookedGrams,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get cookedGrams => $composableBuilder(
    column: $table.cookedGrams,
    builder: (column) => column,
  );

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          RecipeRow,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (RecipeRow, $$RecipesTableReferences),
          RecipeRow,
          PrefetchHooks Function({bool foodId})
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> foodId = const Value.absent(),
            Value<double> cookedGrams = const Value.absent(),
          }) => RecipesCompanion(foodId: foodId, cookedGrams: cookedGrams),
          createCompanionCallback:
              ({
                Value<int> foodId = const Value.absent(),
                required double cookedGrams,
              }) => RecipesCompanion.insert(
                foodId: foodId,
                cookedGrams: cookedGrams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTable, RecipeRow>(table),
                  $$RecipesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$RecipesTableReferences._foodIdTable(
                          db,
                        ),
                        referencedColumn: $$RecipesTableReferences
                            ._foodIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      RecipeRow,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (RecipeRow, $$RecipesTableReferences),
      RecipeRow,
      PrefetchHooks Function({bool foodId})
    >;
typedef $$RecipeIngredientsTableCreateCompanionBuilder =
    RecipeIngredientsCompanion Function({
      Value<int> id,
      required int recipeId,
      required int ingredientId,
      required double grams,
    });
typedef $$RecipeIngredientsTableUpdateCompanionBuilder =
    RecipeIngredientsCompanion Function({
      Value<int> id,
      Value<int> recipeId,
      Value<int> ingredientId,
      Value<double> grams,
    });

final class $$RecipeIngredientsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecipeIngredientsTable,
          RecipeIngredient
        > {
  $$RecipeIngredientsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodsTable _recipeIdTable(_$AppDatabase db) =>
      db.foods.createAlias('recipe_ingredients__recipe_id__foods__id');

  $$FoodsTableProcessedTableManager get recipeId {
    final $_column = $_itemColumn<int>('recipe_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _ingredientIdTable(_$AppDatabase db) =>
      db.foods.createAlias('recipe_ingredients__ingredient_id__foods__id');

  $$FoodsTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<int>('ingredient_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipeIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get recipeId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get ingredientId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get recipeId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get ingredientId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipeIngredientsTable> {
  $$RecipeIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  $$FoodsTableAnnotationComposer get recipeId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get ingredientId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipeIngredientsTable,
          RecipeIngredient,
          $$RecipeIngredientsTableFilterComposer,
          $$RecipeIngredientsTableOrderingComposer,
          $$RecipeIngredientsTableAnnotationComposer,
          $$RecipeIngredientsTableCreateCompanionBuilder,
          $$RecipeIngredientsTableUpdateCompanionBuilder,
          (RecipeIngredient, $$RecipeIngredientsTableReferences),
          RecipeIngredient,
          PrefetchHooks Function({bool recipeId, bool ingredientId})
        > {
  $$RecipeIngredientsTableTableManager(
    _$AppDatabase db,
    $RecipeIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeIngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeIngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeIngredientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recipeId = const Value.absent(),
                Value<int> ingredientId = const Value.absent(),
                Value<double> grams = const Value.absent(),
              }) => RecipeIngredientsCompanion(
                id: id,
                recipeId: recipeId,
                ingredientId: ingredientId,
                grams: grams,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recipeId,
                required int ingredientId,
                required double grams,
              }) => RecipeIngredientsCompanion.insert(
                id: id,
                recipeId: recipeId,
                ingredientId: ingredientId,
                grams: grams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeIngredientsTable, RecipeIngredient>(table),
                  $$RecipeIngredientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recipeId = false, ingredientId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recipeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recipeId,
                        referencedTable: $$RecipeIngredientsTableReferences
                            ._recipeIdTable(db),
                        referencedColumn: $$RecipeIngredientsTableReferences
                            ._recipeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (ingredientId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ingredientId,
                        referencedTable: $$RecipeIngredientsTableReferences
                            ._ingredientIdTable(db),
                        referencedColumn: $$RecipeIngredientsTableReferences
                            ._ingredientIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecipeIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipeIngredientsTable,
      RecipeIngredient,
      $$RecipeIngredientsTableFilterComposer,
      $$RecipeIngredientsTableOrderingComposer,
      $$RecipeIngredientsTableAnnotationComposer,
      $$RecipeIngredientsTableCreateCompanionBuilder,
      $$RecipeIngredientsTableUpdateCompanionBuilder,
      (RecipeIngredient, $$RecipeIngredientsTableReferences),
      RecipeIngredient,
      PrefetchHooks Function({bool recipeId, bool ingredientId})
    >;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  required String name,
  required int position,
  Value<String> icon,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
  Value<String> icon,
});

final class $$RoutinesTableReferences
    extends BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow> {
  $$RoutinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RoutineExercisesTable, List<RoutineExerciseRow>>
  _routineExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineExercises,
    aliasName: 'routines__id__routine_exercises__routine_id',
  );

  $$RoutineExercisesTableProcessedTableManager get routineExercisesRefs {
    final manager = $$RoutineExercisesTableTableManager(
      $_db,
      $_db.routineExercises,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineExercisesRefs(
    Expression<bool> Function($$RoutineExercisesTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableFilterComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  Expression<T> routineExercisesRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTable,
          RoutineRow,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (RoutineRow, $$RoutinesTableReferences),
          RoutineRow,
          PrefetchHooks Function({bool routineExercisesRefs})
        > {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> icon = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                name: name,
                position: position,
                icon: icon,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int position,
                Value<String> icon = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                name: name,
                position: position,
                icon: icon,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, RoutineRow>(table),
                  $$RoutinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (routineExercisesRefs) db.routineExercises,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routineExercisesRefs)
                    await $_getPrefetchedDataByColumns<
                      RoutineRow,
                      $RoutinesTable,
                      RoutineExerciseRow,
                      $RoutineExercisesTable
                    >(
                      currentTable: table,
                      referencedTable: $$RoutinesTableReferences
                          ._routineExercisesRefsTable(db),
                      managerFromTypedResult: (p0) => $$RoutinesTableReferences(
                        db,
                        table,
                        p0,
                      ).routineExercisesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'routine_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTable,
      RoutineRow,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (RoutineRow, $$RoutinesTableReferences),
      RoutineRow,
      PrefetchHooks Function({bool routineExercisesRefs})
    >;
typedef $$RoutineExercisesTableCreateCompanionBuilder =
    RoutineExercisesCompanion Function({
      Value<int> id,
      required int routineId,
      required int exerciseId,
      required int position,
    });
typedef $$RoutineExercisesTableUpdateCompanionBuilder =
    RoutineExercisesCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<int> exerciseId,
      Value<int> position,
    });

final class $$RoutineExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RoutineExercisesTable,
          RoutineExerciseRow
        > {
  $$RoutineExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_exercises__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('routine_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RoutineSetsTable, List<RoutineSet>>
  _routineSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineSets,
    aliasName: 'routine_exercises__id__routine_sets__routine_exercise_id',
  );

  $$RoutineSetsTableProcessedTableManager get routineSetsRefs {
    final manager = $$RoutineSetsTableTableManager(
      $_db,
      $_db.routineSets,
    ).filter((f) => f.routineExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_routineSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutineExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> routineSetsRefs(
    Expression<bool> Function($$RoutineSetsTableFilterComposer f) f,
  ) {
    final $$RoutineSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSets,
      getReferencedColumn: (t) => t.routineExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSetsTableFilterComposer(
            $db: $db,
            $table: $db.routineSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutineExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> routineSetsRefs<T extends Object>(
    Expression<T> Function($$RoutineSetsTableAnnotationComposer a) f,
  ) {
    final $$RoutineSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSets,
      getReferencedColumn: (t) => t.routineExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.routineSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutineExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineExercisesTable,
          RoutineExerciseRow,
          $$RoutineExercisesTableFilterComposer,
          $$RoutineExercisesTableOrderingComposer,
          $$RoutineExercisesTableAnnotationComposer,
          $$RoutineExercisesTableCreateCompanionBuilder,
          $$RoutineExercisesTableUpdateCompanionBuilder,
          (RoutineExerciseRow, $$RoutineExercisesTableReferences),
          RoutineExerciseRow,
          PrefetchHooks Function({
            bool routineId,
            bool exerciseId,
            bool routineSetsRefs,
          })
        > {
  $$RoutineExercisesTableTableManager(
    _$AppDatabase db,
    $RoutineExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<int> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => RoutineExercisesCompanion(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required int exerciseId,
                required int position,
              }) => RoutineExercisesCompanion.insert(
                id: id,
                routineId: routineId,
                exerciseId: exerciseId,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineExercisesTable, RoutineExerciseRow>(
                    table,
                  ),
                  $$RoutineExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineId = false,
                exerciseId = false,
                routineSetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineSetsRefs) db.routineSets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routineId,
                            referencedTable: $$RoutineExercisesTableReferences
                                ._routineIdTable(db),
                            referencedColumn: $$RoutineExercisesTableReferences
                                ._routineIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$RoutineExercisesTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$RoutineExercisesTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineExerciseRow,
                          $RoutineExercisesTable,
                          RoutineSet,
                          $RoutineSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutineExercisesTableReferences
                              ._routineSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutineExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoutineExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineExercisesTable,
      RoutineExerciseRow,
      $$RoutineExercisesTableFilterComposer,
      $$RoutineExercisesTableOrderingComposer,
      $$RoutineExercisesTableAnnotationComposer,
      $$RoutineExercisesTableCreateCompanionBuilder,
      $$RoutineExercisesTableUpdateCompanionBuilder,
      (RoutineExerciseRow, $$RoutineExercisesTableReferences),
      RoutineExerciseRow,
      PrefetchHooks Function({
        bool routineId,
        bool exerciseId,
        bool routineSetsRefs,
      })
    >;
typedef $$RoutineSetsTableCreateCompanionBuilder =
    RoutineSetsCompanion Function({
      Value<int> id,
      required int routineExerciseId,
      required SetType type,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> maxReps,
      Value<int?> durationSeconds,
      Value<double?> distanceKm,
    });
typedef $$RoutineSetsTableUpdateCompanionBuilder =
    RoutineSetsCompanion Function({
      Value<int> id,
      Value<int> routineExerciseId,
      Value<SetType> type,
      Value<double?> weightKg,
      Value<int?> reps,
      Value<int?> maxReps,
      Value<int?> durationSeconds,
      Value<double?> distanceKm,
    });

final class $$RoutineSetsTableReferences
    extends BaseReferences<_$AppDatabase, $RoutineSetsTable, RoutineSet> {
  $$RoutineSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutineExercisesTable _routineExerciseIdTable(_$AppDatabase db) => db
      .routineExercises
      .createAlias('routine_sets__routine_exercise_id__routine_exercises__id');

  $$RoutineExercisesTableProcessedTableManager get routineExerciseId {
    final $_column = $_itemColumn<int>('routine_exercise_id')!;

    final manager = $$RoutineExercisesTableTableManager(
      $_db,
      $_db.routineExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineSetsTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineSetsTable> {
  $$RoutineSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SetType, SetType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxReps => $composableBuilder(
    column: $table.maxReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutineExercisesTableFilterComposer get routineExerciseId {
    final $$RoutineExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineExerciseId,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableFilterComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineSetsTable> {
  $$RoutineSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxReps => $composableBuilder(
    column: $table.maxReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutineExercisesTableOrderingComposer get routineExerciseId {
    final $$RoutineExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineExerciseId,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineSetsTable> {
  $$RoutineSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SetType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get maxReps =>
      $composableBuilder(column: $table.maxReps, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  $$RoutineExercisesTableAnnotationComposer get routineExerciseId {
    final $$RoutineExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineExerciseId,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineSetsTable,
          RoutineSet,
          $$RoutineSetsTableFilterComposer,
          $$RoutineSetsTableOrderingComposer,
          $$RoutineSetsTableAnnotationComposer,
          $$RoutineSetsTableCreateCompanionBuilder,
          $$RoutineSetsTableUpdateCompanionBuilder,
          (RoutineSet, $$RoutineSetsTableReferences),
          RoutineSet,
          PrefetchHooks Function({bool routineExerciseId})
        > {
  $$RoutineSetsTableTableManager(_$AppDatabase db, $RoutineSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineExerciseId = const Value.absent(),
                Value<SetType> type = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> maxReps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
              }) => RoutineSetsCompanion(
                id: id,
                routineExerciseId: routineExerciseId,
                type: type,
                weightKg: weightKg,
                reps: reps,
                maxReps: maxReps,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineExerciseId,
                required SetType type,
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> maxReps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
              }) => RoutineSetsCompanion.insert(
                id: id,
                routineExerciseId: routineExerciseId,
                type: type,
                weightKg: weightKg,
                reps: reps,
                maxReps: maxReps,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineSetsTable, RoutineSet>(table),
                  $$RoutineSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineExerciseId,
                        referencedTable: $$RoutineSetsTableReferences
                            ._routineExerciseIdTable(db),
                        referencedColumn: $$RoutineSetsTableReferences
                            ._routineExerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineSetsTable,
      RoutineSet,
      $$RoutineSetsTableFilterComposer,
      $$RoutineSetsTableOrderingComposer,
      $$RoutineSetsTableAnnotationComposer,
      $$RoutineSetsTableCreateCompanionBuilder,
      $$RoutineSetsTableUpdateCompanionBuilder,
      (RoutineSet, $$RoutineSetsTableReferences),
      RoutineSet,
      PrefetchHooks Function({bool routineExerciseId})
    >;
typedef $$ReviewSettingsRowsTableCreateCompanionBuilder =
    ReviewSettingsRowsCompanion Function({
      Value<int> id,
      Value<int> weekStartDay,
      Value<int> reviewDay,
      Value<int> hour,
      Value<int> minute,
    });
typedef $$ReviewSettingsRowsTableUpdateCompanionBuilder =
    ReviewSettingsRowsCompanion Function({
      Value<int> id,
      Value<int> weekStartDay,
      Value<int> reviewDay,
      Value<int> hour,
      Value<int> minute,
    });

class $$ReviewSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewSettingsRowsTable> {
  $$ReviewSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekStartDay => $composableBuilder(
    column: $table.weekStartDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewDay => $composableBuilder(
    column: $table.reviewDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewSettingsRowsTable> {
  $$ReviewSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekStartDay => $composableBuilder(
    column: $table.weekStartDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewDay => $composableBuilder(
    column: $table.reviewDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewSettingsRowsTable> {
  $$ReviewSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weekStartDay => $composableBuilder(
    column: $table.weekStartDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewDay =>
      $composableBuilder(column: $table.reviewDay, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);
}

class $$ReviewSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewSettingsRowsTable,
          ReviewSettingsRow,
          $$ReviewSettingsRowsTableFilterComposer,
          $$ReviewSettingsRowsTableOrderingComposer,
          $$ReviewSettingsRowsTableAnnotationComposer,
          $$ReviewSettingsRowsTableCreateCompanionBuilder,
          $$ReviewSettingsRowsTableUpdateCompanionBuilder,
          (
            ReviewSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $ReviewSettingsRowsTable,
              ReviewSettingsRow
            >,
          ),
          ReviewSettingsRow,
          PrefetchHooks Function()
        > {
  $$ReviewSettingsRowsTableTableManager(
    _$AppDatabase db,
    $ReviewSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewSettingsRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> weekStartDay = const Value.absent(),
                Value<int> reviewDay = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
              }) => ReviewSettingsRowsCompanion(
                id: id,
                weekStartDay: weekStartDay,
                reviewDay: reviewDay,
                hour: hour,
                minute: minute,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> weekStartDay = const Value.absent(),
                Value<int> reviewDay = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
              }) => ReviewSettingsRowsCompanion.insert(
                id: id,
                weekStartDay: weekStartDay,
                reviewDay: reviewDay,
                hour: hour,
                minute: minute,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewSettingsRowsTable, ReviewSettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReviewSettingsRowsTable,
                    ReviewSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewSettingsRowsTable,
      ReviewSettingsRow,
      $$ReviewSettingsRowsTableFilterComposer,
      $$ReviewSettingsRowsTableOrderingComposer,
      $$ReviewSettingsRowsTableAnnotationComposer,
      $$ReviewSettingsRowsTableCreateCompanionBuilder,
      $$ReviewSettingsRowsTableUpdateCompanionBuilder,
      (
        ReviewSettingsRow,
        BaseReferences<
          _$AppDatabase,
          $ReviewSettingsRowsTable,
          ReviewSettingsRow
        >,
      ),
      ReviewSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$AutoBackupRowsTableCreateCompanionBuilder =
    AutoBackupRowsCompanion Function({
      Value<int> id,
      Value<String?> folder,
      Value<DateTime?> lastReview,
    });
typedef $$AutoBackupRowsTableUpdateCompanionBuilder =
    AutoBackupRowsCompanion Function({
      Value<int> id,
      Value<String?> folder,
      Value<DateTime?> lastReview,
    });

class $$AutoBackupRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AutoBackupRowsTable> {
  $$AutoBackupRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AutoBackupRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AutoBackupRowsTable> {
  $$AutoBackupRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AutoBackupRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutoBackupRowsTable> {
  $$AutoBackupRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => column,
  );
}

class $$AutoBackupRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutoBackupRowsTable,
          AutoBackupRow,
          $$AutoBackupRowsTableFilterComposer,
          $$AutoBackupRowsTableOrderingComposer,
          $$AutoBackupRowsTableAnnotationComposer,
          $$AutoBackupRowsTableCreateCompanionBuilder,
          $$AutoBackupRowsTableUpdateCompanionBuilder,
          (
            AutoBackupRow,
            BaseReferences<_$AppDatabase, $AutoBackupRowsTable, AutoBackupRow>,
          ),
          AutoBackupRow,
          PrefetchHooks Function()
        > {
  $$AutoBackupRowsTableTableManager(
    _$AppDatabase db,
    $AutoBackupRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutoBackupRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AutoBackupRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AutoBackupRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> folder = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
              }) => AutoBackupRowsCompanion(
                id: id,
                folder: folder,
                lastReview: lastReview,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> folder = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
              }) => AutoBackupRowsCompanion.insert(
                id: id,
                folder: folder,
                lastReview: lastReview,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AutoBackupRowsTable, AutoBackupRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AutoBackupRowsTable,
                    AutoBackupRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AutoBackupRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutoBackupRowsTable,
      AutoBackupRow,
      $$AutoBackupRowsTableFilterComposer,
      $$AutoBackupRowsTableOrderingComposer,
      $$AutoBackupRowsTableAnnotationComposer,
      $$AutoBackupRowsTableCreateCompanionBuilder,
      $$AutoBackupRowsTableUpdateCompanionBuilder,
      (
        AutoBackupRow,
        BaseReferences<_$AppDatabase, $AutoBackupRowsTable, AutoBackupRow>,
      ),
      AutoBackupRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsRowsTableCreateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      Value<int> defaultRestSeconds,
      Value<bool> keepScreenOn,
      Value<bool> vibrateOnRestEnd,
      Value<int> restEndAlert,
      Value<bool> foodReminderOn,
      Value<int> foodReminderMinute1,
      Value<int> foodReminderMinute2,
      Value<bool> weightReminderOn,
      Value<int> weightReminderDay,
      Value<int> weightReminderMinute,
      Value<bool> eatingWindowOn,
      Value<int> eatingWindowStart,
      Value<int> eatingWindowLength,
      Value<bool> addBurntToLeft,
      Value<int> sugarTargetG,
    });
typedef $$AppSettingsRowsTableUpdateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      Value<int> defaultRestSeconds,
      Value<bool> keepScreenOn,
      Value<bool> vibrateOnRestEnd,
      Value<int> restEndAlert,
      Value<bool> foodReminderOn,
      Value<int> foodReminderMinute1,
      Value<int> foodReminderMinute2,
      Value<bool> weightReminderOn,
      Value<int> weightReminderDay,
      Value<int> weightReminderMinute,
      Value<bool> eatingWindowOn,
      Value<int> eatingWindowStart,
      Value<int> eatingWindowLength,
      Value<bool> addBurntToLeft,
      Value<int> sugarTargetG,
    });

class $$AppSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vibrateOnRestEnd => $composableBuilder(
    column: $table.vibrateOnRestEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restEndAlert => $composableBuilder(
    column: $table.restEndAlert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get foodReminderOn => $composableBuilder(
    column: $table.foodReminderOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodReminderMinute1 => $composableBuilder(
    column: $table.foodReminderMinute1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodReminderMinute2 => $composableBuilder(
    column: $table.foodReminderMinute2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weightReminderOn => $composableBuilder(
    column: $table.weightReminderOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightReminderDay => $composableBuilder(
    column: $table.weightReminderDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightReminderMinute => $composableBuilder(
    column: $table.weightReminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get eatingWindowOn => $composableBuilder(
    column: $table.eatingWindowOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eatingWindowStart => $composableBuilder(
    column: $table.eatingWindowStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eatingWindowLength => $composableBuilder(
    column: $table.eatingWindowLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get addBurntToLeft => $composableBuilder(
    column: $table.addBurntToLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sugarTargetG => $composableBuilder(
    column: $table.sugarTargetG,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vibrateOnRestEnd => $composableBuilder(
    column: $table.vibrateOnRestEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restEndAlert => $composableBuilder(
    column: $table.restEndAlert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get foodReminderOn => $composableBuilder(
    column: $table.foodReminderOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodReminderMinute1 => $composableBuilder(
    column: $table.foodReminderMinute1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodReminderMinute2 => $composableBuilder(
    column: $table.foodReminderMinute2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weightReminderOn => $composableBuilder(
    column: $table.weightReminderOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightReminderDay => $composableBuilder(
    column: $table.weightReminderDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightReminderMinute => $composableBuilder(
    column: $table.weightReminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get eatingWindowOn => $composableBuilder(
    column: $table.eatingWindowOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eatingWindowStart => $composableBuilder(
    column: $table.eatingWindowStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eatingWindowLength => $composableBuilder(
    column: $table.eatingWindowLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get addBurntToLeft => $composableBuilder(
    column: $table.addBurntToLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sugarTargetG => $composableBuilder(
    column: $table.sugarTargetG,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepScreenOn => $composableBuilder(
    column: $table.keepScreenOn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vibrateOnRestEnd => $composableBuilder(
    column: $table.vibrateOnRestEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restEndAlert => $composableBuilder(
    column: $table.restEndAlert,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get foodReminderOn => $composableBuilder(
    column: $table.foodReminderOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get foodReminderMinute1 => $composableBuilder(
    column: $table.foodReminderMinute1,
    builder: (column) => column,
  );

  GeneratedColumn<int> get foodReminderMinute2 => $composableBuilder(
    column: $table.foodReminderMinute2,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get weightReminderOn => $composableBuilder(
    column: $table.weightReminderOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightReminderDay => $composableBuilder(
    column: $table.weightReminderDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightReminderMinute => $composableBuilder(
    column: $table.weightReminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get eatingWindowOn => $composableBuilder(
    column: $table.eatingWindowOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eatingWindowStart => $composableBuilder(
    column: $table.eatingWindowStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eatingWindowLength => $composableBuilder(
    column: $table.eatingWindowLength,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get addBurntToLeft => $composableBuilder(
    column: $table.addBurntToLeft,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sugarTargetG => $composableBuilder(
    column: $table.sugarTargetG,
    builder: (column) => column,
  );
}

class $$AppSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsRowsTable,
          AppSettingsRow,
          $$AppSettingsRowsTableFilterComposer,
          $$AppSettingsRowsTableOrderingComposer,
          $$AppSettingsRowsTableAnnotationComposer,
          $$AppSettingsRowsTableCreateCompanionBuilder,
          $$AppSettingsRowsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsRowsTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsRowsTableTableManager(
    _$AppDatabase db,
    $AppSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> defaultRestSeconds = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
                Value<bool> vibrateOnRestEnd = const Value.absent(),
                Value<int> restEndAlert = const Value.absent(),
                Value<bool> foodReminderOn = const Value.absent(),
                Value<int> foodReminderMinute1 = const Value.absent(),
                Value<int> foodReminderMinute2 = const Value.absent(),
                Value<bool> weightReminderOn = const Value.absent(),
                Value<int> weightReminderDay = const Value.absent(),
                Value<int> weightReminderMinute = const Value.absent(),
                Value<bool> eatingWindowOn = const Value.absent(),
                Value<int> eatingWindowStart = const Value.absent(),
                Value<int> eatingWindowLength = const Value.absent(),
                Value<bool> addBurntToLeft = const Value.absent(),
                Value<int> sugarTargetG = const Value.absent(),
              }) => AppSettingsRowsCompanion(
                id: id,
                defaultRestSeconds: defaultRestSeconds,
                keepScreenOn: keepScreenOn,
                vibrateOnRestEnd: vibrateOnRestEnd,
                restEndAlert: restEndAlert,
                foodReminderOn: foodReminderOn,
                foodReminderMinute1: foodReminderMinute1,
                foodReminderMinute2: foodReminderMinute2,
                weightReminderOn: weightReminderOn,
                weightReminderDay: weightReminderDay,
                weightReminderMinute: weightReminderMinute,
                eatingWindowOn: eatingWindowOn,
                eatingWindowStart: eatingWindowStart,
                eatingWindowLength: eatingWindowLength,
                addBurntToLeft: addBurntToLeft,
                sugarTargetG: sugarTargetG,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> defaultRestSeconds = const Value.absent(),
                Value<bool> keepScreenOn = const Value.absent(),
                Value<bool> vibrateOnRestEnd = const Value.absent(),
                Value<int> restEndAlert = const Value.absent(),
                Value<bool> foodReminderOn = const Value.absent(),
                Value<int> foodReminderMinute1 = const Value.absent(),
                Value<int> foodReminderMinute2 = const Value.absent(),
                Value<bool> weightReminderOn = const Value.absent(),
                Value<int> weightReminderDay = const Value.absent(),
                Value<int> weightReminderMinute = const Value.absent(),
                Value<bool> eatingWindowOn = const Value.absent(),
                Value<int> eatingWindowStart = const Value.absent(),
                Value<int> eatingWindowLength = const Value.absent(),
                Value<bool> addBurntToLeft = const Value.absent(),
                Value<int> sugarTargetG = const Value.absent(),
              }) => AppSettingsRowsCompanion.insert(
                id: id,
                defaultRestSeconds: defaultRestSeconds,
                keepScreenOn: keepScreenOn,
                vibrateOnRestEnd: vibrateOnRestEnd,
                restEndAlert: restEndAlert,
                foodReminderOn: foodReminderOn,
                foodReminderMinute1: foodReminderMinute1,
                foodReminderMinute2: foodReminderMinute2,
                weightReminderOn: weightReminderOn,
                weightReminderDay: weightReminderDay,
                weightReminderMinute: weightReminderMinute,
                eatingWindowOn: eatingWindowOn,
                eatingWindowStart: eatingWindowStart,
                eatingWindowLength: eatingWindowLength,
                addBurntToLeft: addBurntToLeft,
                sugarTargetG: sugarTargetG,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsRowsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsRowsTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsRowsTable,
      AppSettingsRow,
      $$AppSettingsRowsTableFilterComposer,
      $$AppSettingsRowsTableOrderingComposer,
      $$AppSettingsRowsTableAnnotationComposer,
      $$AppSettingsRowsTableCreateCompanionBuilder,
      $$AppSettingsRowsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsRowsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$WeightEntriesTableTableManager get weightEntries =>
      $$WeightEntriesTableTableManager(_db, _db.weightEntries);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db, _db.foods);
  $$MealSlotsTableTableManager get mealSlots =>
      $$MealSlotsTableTableManager(_db, _db.mealSlots);
  $$SkippedMealSlotsTableTableManager get skippedMealSlots =>
      $$SkippedMealSlotsTableTableManager(_db, _db.skippedMealSlots);
  $$FoodLogEntriesTableTableManager get foodLogEntries =>
      $$FoodLogEntriesTableTableManager(_db, _db.foodLogEntries);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$ServingsTableTableManager get servings =>
      $$ServingsTableTableManager(_db, _db.servings);
  $$EntryServingsTableTableManager get entryServings =>
      $$EntryServingsTableTableManager(_db, _db.entryServings);
  $$TargetOverridesTableTableManager get targetOverrides =>
      $$TargetOverridesTableTableManager(_db, _db.targetOverrides);
  $$WorkoutsTableTableManager get workouts =>
      $$WorkoutsTableTableManager(_db, _db.workouts);
  $$WorkoutExercisesTableTableManager get workoutExercises =>
      $$WorkoutExercisesTableTableManager(_db, _db.workoutExercises);
  $$WorkoutSetsTableTableManager get workoutSets =>
      $$WorkoutSetsTableTableManager(_db, _db.workoutSets);
  $$SavedMealsTableTableManager get savedMeals =>
      $$SavedMealsTableTableManager(_db, _db.savedMeals);
  $$SavedMealItemsTableTableManager get savedMealItems =>
      $$SavedMealItemsTableTableManager(_db, _db.savedMealItems);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$RecipeIngredientsTableTableManager get recipeIngredients =>
      $$RecipeIngredientsTableTableManager(_db, _db.recipeIngredients);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$RoutineExercisesTableTableManager get routineExercises =>
      $$RoutineExercisesTableTableManager(_db, _db.routineExercises);
  $$RoutineSetsTableTableManager get routineSets =>
      $$RoutineSetsTableTableManager(_db, _db.routineSets);
  $$ReviewSettingsRowsTableTableManager get reviewSettingsRows =>
      $$ReviewSettingsRowsTableTableManager(_db, _db.reviewSettingsRows);
  $$AutoBackupRowsTableTableManager get autoBackupRows =>
      $$AutoBackupRowsTableTableManager(_db, _db.autoBackupRows);
  $$AppSettingsRowsTableTableManager get appSettingsRows =>
      $$AppSettingsRowsTableTableManager(_db, _db.appSettingsRows);
}
