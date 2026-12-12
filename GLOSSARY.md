# Rep & Plate

A personal app that tracks what you eat and how you train, so you can reach a body-weight Goal.

## Food

**Food**:
One edible item with nutrition values per 100 g. It can come from TKPI, a barcode, a label, manual entry, or a Recipe.
_Avoid_: Ingredient (except inside a Recipe), product, item

**Serving**:
A named amount of a Food with a fixed gram weight, such as "1 potong = 25 g".
_Avoid_: Portion, unit

**Saved Meal**:
A named, reusable group of Foods with amounts that you eat together, such as "My breakfast".
_Avoid_: Meal (alone), preset, combo

**Recipe**:
A list of raw ingredient Foods with weights, cooked into one new Food whose nutrition per 100 g comes from the total cooked weight.
_Avoid_: Dish, Saved Meal

**Food Log Entry**:
One record of food you ate, with a date, time, meal slot, amount, and a fixed copy of its nutrition values at that time.
_Avoid_: Meal, diary entry, log

**Quick Add**:
A Food Log Entry with calories that you type, and no Food. Its Accuracy Level is Low, and each macro that you leave empty is N/A.
_Avoid_: Manual entry (that makes a Food)

**Meal Slot**:
The time-of-day group of a Food Log Entry. Defaults: Breakfast, Lunch, Dinner, Snack; the user can rename, add, remove and reorder them.
_Avoid_: Meal (alone)

**Accuracy Level**:
How much you can trust a Food Log Entry's values: High, Medium, or Low, with a short reason.
_Avoid_: Confidence, accuracy percentage

**N/A**:
The value of a nutrient that the source does not give. It is left out of totals, and the total shows how many N/A values it left out.
_Avoid_: Unknown, zero, null

**AI Prompt**:
A fixed text that the app gives you to paste into your own AI chat, so the AI replies in a format the app can read.
_Avoid_: Scan, AI scan

**TKPI**:
Tabel Komposisi Pangan Indonesia 2017, the Indonesian Ministry of Health's food composition table, built into the app.

## Training

**Exercise**:
One movement, such as "Bench Press", from the built-in library or made by you.
_Avoid_: Movement, lift

**Exercise Type**:
The kind of measurement an Exercise uses, such as Weight & Reps, Duration, or Weight & Distance. It decides which fields a Set has.

**Routine**:
A saved plan of Exercises with target sets, such as "Push Day".
_Avoid_: Template, program, plan

**Workout**:
One training session that you did, with its Exercises and Sets. It has a name, taken from its Routine or "Workout", that you can change. Only ticked Sets are kept when you finish it.
_Avoid_: Session, training

**Set**:
One round of an Exercise in a Workout, recorded in the fields of its Exercise Type.

**Set Type**:
Warm-up, Normal, Drop set, or Failure. Warm-up Sets do not count toward Volume or Personal Records.

**Superset**:
Two or more Exercises in a Workout that you do in turn. The rest timer starts after a Set of the last Exercise.
_Avoid_: Circuit, pair

**Volume**:
The sum of weight × reps over a group of Sets.
_Avoid_: Work, tonnage, load

**Estimated 1-Rep Max**:
The weight that you can probably lift one time, calculated from the weight and reps of a Set that is not a warm-up.
_Avoid_: 1RM (in prose), max

**Personal Record**:
Your best result for an Exercise.
_Avoid_: PR (in prose), max

## Goal and review

**Goal**:
Lose, Maintain, or Gain, with a target rate in kg per week.

**Calorie Target**:
The daily kcal amount that the app derives from your profile and Goal, or that you set by hand.
_Avoid_: Budget, limit

**Calories Burnt**:
The estimated kcal that a Workout burns. The app estimates it from the Workout's duration and your body weight, and you can replace the estimate by hand. It does not change the Calorie Target, but the calories left for a day include it.
_Avoid_: Calories out, expenditure

**Weight Entry**:
One body-weight measurement on a date.

**Weekly Review**:
The summary of one week of eating, training, and weight trend, with an AI Prompt for coaching.
_Avoid_: Report, check-in
