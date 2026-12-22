# Rep & Plate

A personal app that tracks what you eat and how you train, so you can reach a body-weight Goal.

## Food

**Food**:
One edible item with nutrition values per 100 g. It can come from TKPI, a barcode, a label, manual entry, or a Recipe.
_Avoid_: Ingredient (except inside a Recipe), product, item

**Serving**:
A named amount of a Food with a fixed gram weight, such as "1 potong = 25 g".
_Avoid_: Portion (alone), unit

**Saved Food**:
A Food that you keep because you eat it often. One tap logs its Usual Portion.
_Avoid_: Favorite, portion template

**Usual Portion**:
The weight in grams of a Food that you normally eat. It is optional, and it is not a Serving: it has no name.
_Avoid_: Default Serving

**Saved Meal**:
A named, reusable group of Foods with amounts that you eat together, such as "My breakfast". It is for one Meal Slot.
_Avoid_: Meal (alone), preset, combo

**Skipped Meal Slot**:
A mark that says you chose not to eat in a Meal Slot on one day. It is different from an empty Meal Slot, where you maybe forgot to log. You can see it day by day, and the Weekly Review counts it.
_Avoid_: Missed meal

**Eating Window**:
The daily time range in which you eat. The time outside it is the fast. The app shows the fasting hours from your Food Log Entries.
_Avoid_: Fasting timer, diet protocol

**Recipe**:
A list of raw ingredient Foods with weights, cooked into one new Food whose nutrition per 100 g comes from the total cooked weight.
_Avoid_: Dish, Saved Meal

**Food Log Entry**:
One record of food you ate, with a date, time, meal slot, amount, and a fixed copy of its nutrition values at that time.
_Avoid_: Meal, diary entry, log

**Quick Add**:
A Food Log Entry with calories that you type, and no Food. Its Accuracy Level is Low, and each macro or sugar value that you leave empty is N/A.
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

**Rep Range**:
A minimum and a maximum number of reps, such as 8–12, that a Routine sets as the target of an Exercise. A Set in a Workout still records one whole number of reps.
_Avoid_: Rep target (when a range is meant)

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
_Avoid_: max. "Est. 1RM" is allowed only as a short label on screen, not in prose.

**Personal Record**:
Your best result for an Exercise.
_Avoid_: max. "PR" is allowed only as a short label on screen, not in prose.

## Goal and review

**Goal**:
Lose, Maintain, or Gain, with a target rate in kg per week.

**Calorie Target**:
The daily kcal amount that the app derives from your profile and Goal, or that you set by hand.
_Avoid_: Budget, limit

**Sugar Target**:
A daily limit for sugar, in grams. The default is 50 g. It is a limit, not a goal: the day shows a warning when the total passes it. Foods with no sugar value count as 0 g, and the day says the total is incomplete.
_Avoid_: Sugar goal (a Goal is about body weight)

**Calories Burnt**:
The estimated kcal that a Workout burns. The app estimates it from the MET of each Exercise, the time spent, and your body weight. You can replace the estimate by hand. It does not change the Calorie Target. A global switch decides if the calories left for a day include it; the default is yes.
_Avoid_: Calories out, expenditure

**MET**:
The energy cost of an Exercise as a multiple of resting energy use. Each built-in Exercise has its own. A custom Exercise gets its MET from its Effort.
_Avoid_: Burn rate

**Effort**:
How hard a timed custom Exercise is: Light, Moderate, or Vigorous. It sets the MET. Only timed Sets use it, so the app asks only for Exercise Types with a duration. You choose it once, when you make the Exercise, so you never choose it again during a Workout. The default is Moderate.
_Avoid_: Intensity, RPE

**Goal Weight**:
An optional body weight that you want to reach. It shows an estimated finish date and goes in the AI coach prompt. It does not change the Calorie Target. The app refuses a Goal Weight on the wrong side of the current weight: Lose needs a lower one, Gain needs a higher one. Maintain has none.
_Avoid_: Target weight (Calorie Target is a different thing)

**Weight Entry**:
One body-weight measurement on a date.

**Current Weight**:
The kg of your newest Weight Entry, or the weight in your profile when you have no Weight Entry. Everything that depends on your body weight uses it: the Calorie Target, the protein target, Calories Burnt, Goal Weight and the finish date.
_Avoid_: Profile weight, latest weight

**Weekly Review**:
The summary of one week of eating, training, and weight trend, with an AI Prompt for coaching.
_Avoid_: Report, check-in
