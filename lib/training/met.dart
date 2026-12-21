/// MET of general weight training (Compendium of Physical Activities, "resistance training, general").
/// Used for Workout time that no Set with its own time covers, and for an Exercise without a MET.
const weightTrainingMet = 5.0;

// Compendium of Physical Activities values, rounded. By library category, except cardio by name.
const _categoryMet = {
  'strength': weightTrainingMet,
  'stretching': 2.3,
  'plyometrics': 8.0,
  'powerlifting': 6.0,
  'olympic weightlifting': 6.0,
  'strongman': 6.0,
};

const _cardioMet = {
  'Bicycling': 8.0,
  'Bicycling, Stationary': 7.0,
  'Burpees': 8.0,
  'Elliptical Trainer': 5.0,
  'Fan Bike': 7.0,
  'Jogging, Treadmill': 7.0,
  'Jumping Jacks': 8.0,
  'Prowler Sprint': 8.0,
  'Recumbent Bike': 5.0,
  'Rope Jumping': 11.0,
  'Rowing, Stationary': 7.0,
  'Running, Treadmill': 9.8,
  'Shadow Boxing': 5.5,
  'Skating': 7.0,
  'Stairmaster': 9.0,
  'Step Mill': 9.0,
  'Trail Running/Walking': 7.5,
  'Walking, Treadmill': 3.5,
};

/// The hidden MET of a built-in library Exercise.
double builtInMet(String name, String? category) =>
    _cardioMet[name] ?? _categoryMet[category] ?? weightTrainingMet;

/// How hard a custom Exercise is. Sets its MET.
/// 3.5 is resistance training, 8-15 reps (code 02054) in the 2024 Adult Compendium of Physical Activities.
/// 8.0 is vigorous calisthenics in the older Compendium; the 2024 edition has 7.5.
enum Effort {
  light('Light', 3.5),
  moderate('Moderate', weightTrainingMet),
  vigorous('Vigorous', 8.0);

  const Effort(this.label, this.met);
  final String label;
  final double met;

  /// The Effort of a stored MET. A custom Exercise from before Effort existed has none and counts as Moderate.
  static Effort ofMet(double? met) => values.firstWhere((e) => e.met == met, orElse: () => moderate);
}
