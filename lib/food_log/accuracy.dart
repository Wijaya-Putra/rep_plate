import '../nutrition/nutrients.dart';

enum AccuracyLevel {
  high('High'),
  medium('Medium'),
  low('Low');

  const AccuracyLevel(this.label);
  final String label;
}

/// How much the user can trust a Food Log Entry's values, with a short reason.
typedef Accuracy = ({AccuracyLevel level, String reason});

/// The Accuracy Level rules of spec #25. [weighed] is true for grams or a weighed Serving.
Accuracy accuracyOf(FoodSource source, {required bool weighed}) => switch ((source, weighed)) {
      (FoodSource.mealPhoto, _) => (level: AccuracyLevel.low, reason: 'AI meal-photo estimate'),
      (FoodSource.estimate, true) => (level: AccuracyLevel.medium, reason: 'Estimated values, weighed amount'),
      (FoodSource.estimate, false) => (level: AccuracyLevel.low, reason: 'Estimated values, guessed amount'),
      (_, true) => (level: AccuracyLevel.high, reason: 'Good values, weighed amount'),
      (_, false) => (level: AccuracyLevel.medium, reason: 'Good values, guessed Serving'),
    };
