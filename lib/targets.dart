enum Sex { male, female }

enum ActivityLevel {
  sedentary(1.2, 'Sedentary · little or no exercise'),
  light(1.375, 'Light · exercise 1–3 days'),
  moderate(1.55, 'Moderate · exercise 3–5 days'),
  active(1.725, 'Active · exercise 6–7 days'),
  veryActive(1.9, 'Very active · hard daily training or physical job');

  const ActivityLevel(this.factor, this.label);
  final double factor;
  final String label;
}

enum Goal { lose, maintain, gain }

const kcalPerKg = 7700;

class Profile {
  const Profile({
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

  final Sex sex;
  final int ageYears;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final Goal goal;

  /// Always positive; [goal] gives the direction.
  final double rateKgPerWeek;

  final String? name;
  final String? photoBase64;

  /// Optional. Only shows a finish date; never changes the Calorie Target.
  final double? goalWeightKg;

  /// The same profile at another weight.
  Profile withWeight(double kg) => Profile(
      sex: sex,
      ageYears: ageYears,
      heightCm: heightCm,
      weightKg: kg,
      activity: activity,
      goal: goal,
      rateKgPerWeek: rateKgPerWeek,
      name: name,
      photoBase64: photoBase64,
      goalWeightKg: goalWeightKg);

  /// One line for the Profile tab, such as "Lose 0.5 kg per week · 2209 kcal per day".
  String get goalSummary => '${goal.name[0].toUpperCase()}${goal.name.substring(1)}'
      '${goal == Goal.maintain ? '' : ' $rateKgPerWeek kg per week'}'
      ' · $calorieTarget kcal per day';

  /// Mifflin-St Jeor BMR × activity factor, in kcal per day.
  double get energyUse =>
      (10 * weightKg + 6.25 * heightCm - 5 * ageYears + (sex == Sex.male ? 5 : -161)) *
      activity.factor;

  int get calorieTarget => calorieTargetFor(energyUse);

  /// The Calorie Target for a given daily energy use, by Goal and rate.
  int calorieTargetFor(double energyUse) {
    final change = rateKgPerWeek * kcalPerKg / 7;
    return switch (goal) {
      Goal.lose => energyUse - change,
      Goal.maintain => energyUse,
      Goal.gain => energyUse + change,
    }.round();
  }

  List<Object?> get _fields =>
      [sex, ageYears, heightCm, weightKg, activity, goal, rateKgPerWeek, name, photoBase64, goalWeightKg];

  @override
  bool operator ==(Object other) =>
      other is Profile && _fields.indexed.every((f) => f.$2 == other._fields[f.$1]);

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() => 'Profile$_fields';
}

/// The error for a Goal Weight on the wrong side of [weightKg], or null when it is fine.
String? goalWeightError(Goal goal, double weightKg, double goalWeightKg) {
  final w = weightKg == weightKg.roundToDouble() ? weightKg.round().toString() : weightKg.toString();
  return switch (goal) {
    Goal.lose when goalWeightKg >= weightKg => 'For Lose, Goal Weight must be below your weight of $w kg',
    Goal.gain when goalWeightKg <= weightKg => 'For Gain, Goal Weight must be above your weight of $w kg',
    Goal.maintain => 'Maintain has no Goal Weight',
    _ => null,
  };
}

/// When [p] reaches its Goal Weight from [today], or null without a Goal Weight.
DateTime? finishDate(Profile p, DateTime today) {
  final g = p.goalWeightKg;
  if (g == null || p.goal == Goal.maintain || p.rateKgPerWeek <= 0) return null;
  final days = ((g - p.weightKg).abs() / p.rateKgPerWeek * 7).ceil();
  return DateTime(today.year, today.month, today.day + days);
}
