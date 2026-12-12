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
      [sex, ageYears, heightCm, weightKg, activity, goal, rateKgPerWeek, name, photoBase64];

  @override
  bool operator ==(Object other) =>
      other is Profile && _fields.indexed.every((f) => f.$2 == other._fields[f.$1]);

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() => 'Profile$_fields';
}
