# Rep & Plate — Specification

A personal Android app (Flutter) that tracks food and strength training, so one user can reach a body-weight Goal. Terms in **bold** are defined in [`GLOSSARY.md`](../GLOSSARY.md). Key decisions: [ADR 0001](adr/0001-ai-through-copy-paste.md) (AI through copy and paste), [ADR 0002](adr/0002-local-only-data.md) (local-only data), [ADR 0003](adr/0003-barcode-lookup-exception.md) (barcode lookup is the one network exception), [ADR 0004](adr/0004-shadcn-ui-for-all-screens.md) (shadcn_ui for all screens).

## Scope

- One user, Android only. Not in an app store: the APK is a GitHub Release (see [`release.md`](release.md)). iOS is out of scope.
- All data is local (Drift / SQLite). No account, no server, no sync. Only the barcode lookup uses the network.
- UI language: English. Food names follow the local language (Indonesian first).
- Units: kg, g, km, m, kcal. No unit setting.
- Formats: the time of a Set, a rest and a Workout is m:ss, clock times are 24-hour, a full date is `10 Dec 2026`. Large numbers have a thousands separator, except in an input. A decimal can have a comma or a point. AI Prompts and file names use ISO dates.
- No AI API. AI is used only through **AI Prompts** that the user copies into their own AI chat.

### Out of scope

Social feed, followers, exercise videos, iOS, cloud sync, unit settings, macro targets set by hand, open-ended micronutrient lists beyond the set below.

## Tech stack

| Concern | Choice |
|---|---|
| UI | `shadcn_ui` (ADR 0004), 4 tabs: Home, Food, Workout, Profile |
| Database | Drift |
| State | Plain Flutter `ChangeNotifier` |
| Barcode | `mobile_scanner` |
| Label scan | `google_mlkit_text_recognition`, on the phone |
| Notifications | `flutter_local_notifications` |
| Barcode lookup | Open Food Facts API (no key) |
| Food table | TKPI 2017, bundled offline |
| Exercise library | free-exercise-db (Unlicense), all 800+ exercises **with images**, bundled offline |

Test device: the user's own Android phone over USB.

## Phase 1 — Food

### Profile, Goal and Calorie Target
- Profile: sex, age, height, weight, activity level. Name and photo are optional.
- **Current Weight**: the newest **Weight Entry**, or the profile weight when there is none. Energy use, the Calorie Target, the protein target, Calories Burnt and the Goal Weight check use it.
- The weight field in "Profile and Goal" shows the Current Weight. Another value logs a Weight Entry for today.
- Daily energy use = Mifflin-St Jeor BMR × activity factor.
- **Goal**: Lose, Maintain or Gain, with a rate in kg/week.
- **Calorie Target** = energy use ± (rate × 7700 kcal / 7). The user can override it. An override stays when the weight changes.
- Macro targets: protein 2.0 g per kg Current Weight, fat 25 % of kcal, carbohydrates = the rest. They cannot be edited by hand.
- **Sugar Target**: a daily limit, 50 g by default. The user can change it. It is not part of the Calorie Target.
- **Goal Weight**: optional, for Lose and Gain only. It shows an estimated finish date from the Current Weight and the rate. It does not change the Calorie Target. A Goal Weight on the wrong side of the Current Weight blocks Save.

### Nutrients
- Core: energy (kcal), protein, carbohydrates, sugar, fiber, fat, saturated fat, sodium.
- Optional: cholesterol, potassium, calcium, phosphorus, iron, zinc, copper, vitamin A, thiamin, riboflavin, niacin, vitamin C.
- The Food Diary shows five main numbers: kcal, carbs, sugar, protein and fat. The other nutrients are only in the Food form and in the AI coach prompt.
- A missing value is **N/A**, never 0. N/A values are left out of totals. In the Food Diary and Food Stats, a macro total that leaves out N/A values shows how many, e.g. `3 N/A`.
- Sugar is the exception: a missing value counts as 0 g and the day shows "Sugar incomplete". A tap lists the Foods and **Quick Adds** without a value, each with an "Add sugar" link.

### Food sources
- Label scan, barcode or meal photo: see Phase 3.
- Manual entry: the user states whether the values come from a label or are an estimate.
- **TKPI** is in the app and the app layer can search it by Indonesian name, offline. No screen has this search yet. TKPI has no sugar or saturated fat, so TKPI Foods have N/A for those.
- A **Food** stores nutrition per 100 g. A Food can have named **Servings** (e.g. `1 potong = 25 g`), each marked "weighed" or "guessed", and one optional **Usual Portion** in grams.

### Saved Foods, Saved Meals and Recipes
- The Foods screen has two tabs: Saved Foods and Saved Meals.
- **Saved Food**: one tap logs its Usual Portion. Without one, it logs the last amount, else the first Serving, else 100 g. The tab lists every Food in the app.
- **Saved Meal**: a named group of Foods with amounts; adding it creates one Food Log Entry per Food. The user can leave out Foods and picks the Meal Slot when logging. A Meal Slot of the Food Diary can be saved as a Saved Meal.
- **Recipe**: raw ingredient Foods with weights + total cooked weight → a new Food with nutrition per 100 g of the cooked dish. Only the app layer has this. No screen makes a Recipe yet.

### Food Log
- **Food Log Entry**: date, time, **Meal Slot**, amount (g), and a **copy** of the nutrition values at log time. Editing a Food later does not change past entries, unless the user picks "Apply to past entries". "Add sugar" also fills the past entries of that Food that have no sugar value.
- Meal Slots: Breakfast, Lunch, Dinner, Snack by default; the user can rename, add, remove and reorder them.
- Fast entry: recent Foods, a one-tap add with Undo, and chips for the Usual Portion and common grams.
- **Quick Add**: typed calories with no Food. Macros and sugar are optional. The link "Just add calories" shows when a search finds nothing.
- Meal Slot options: skip, save as Saved Meal, or copy a meal from one of the last 4 logged days (at most 30 days back).
- **Skipped Meal Slot**: only an empty Meal Slot can be skipped. It shows "Skipped". Adding a Food clears the skip.
- Calories left = Calorie Target + Calories Burnt − eaten. A setting can leave out Calories Burnt (see Phase 2).

### Food Stats
- Day, week or month: kcal against the Calorie Target, and sugar against the Sugar Target. Day and week also show kcal per Meal Slot.
- Sugar over the Sugar Target is amber, in the Food Diary and in the chart.
- The month counts the days under and over the target. A logged day is on target when its calories left are not below zero.

### Eating Window
- **Eating Window**: off by default. Presets 16:8, 18:6 and 20:4, or a custom length. When the user moves the start or the end, the other one moves too, so the length stays.
- The Food Diary shows the window and, for today, the hours since the last Food Log Entry.
- An entry outside the window gets a soft marker. The app never blocks it. There is no timer and no notification.

### Accuracy Level
Every Food Log Entry has an **Accuracy Level** with a short reason. An amount in grams counts as weighed:

| Level | When |
|---|---|
| High | Values from label, barcode, TKPI, or a Recipe of such Foods, **and** amount weighed (grams on a scale or a weighed Serving) |
| Medium | Good values but amount guessed (guessed Serving), or manual values marked as an estimate with a weighed amount |
| Low | AI meal-photo estimate, Quick Add, or estimate values with a guessed amount |

The Weekly Review shows the share of kcal from High-accuracy entries. No screen shows the level or the reason of one entry yet.

## Phase 2 — Training

### Exercises
- Built-in library: all of free-exercise-db with images, plus custom **Exercises**. The user can search by name and filter by muscle and equipment.
- **Exercise Types**:

| Exercise Type | Set fields |
|---|---|
| Weight & Reps | kg, reps |
| Bodyweight Reps | reps |
| Weighted Bodyweight | +kg, reps |
| Assisted Bodyweight | −kg, reps |
| Duration | time |
| Weight & Duration | kg, time |
| Distance & Duration | km, time |
| Weight & Distance | kg, km |

### Routines and Workouts
- The Workout tab has two tabs: Routines and History.
- **Routine**: a saved list of Exercises with target Sets, and one of 12 icons.
- **Rep Range**: a target Set has one number of reps, or Min reps and Max reps. In a Workout the range is a hint in the empty reps field; the Set stores one whole number.
- **Workout**: start empty, from a Routine, or as a repeat of a past Workout; log each **Set** and tick it when done; the previous result is shown next to each Set. Duration, Volume and Sets stay fixed at the top.
- **Set Type**: Warm-up, Normal, Drop set, Failure. Warm-up Sets do not count toward Volume or Personal Records.
- **Superset**: the user links Exercises in a Workout. The rest timer starts after a Set of the last Exercise. Routines have no Supersets.
- Rest timer between Sets, with a default rest and a rest per Exercise. Both take a custom m:ss time. The timer goes away at 0:00.
- Rest end alert: Off, Vibrate, Soft sound (default) or Alarm sound. It also works in the background.
- Finish: the user keeps only ticked Sets or ticks them all, and can change the duration and Calories Burnt.
- Workout history per Workout and per Exercise. The user can edit and delete a past Workout.

### Measures
- **Volume** = Σ external kg × reps over non-warm-up Sets. Only Weight & Reps and Weighted Bodyweight add to it. The Statistics screen can also show total reps or duration per Workout.
- **Calories Burnt**: an estimate, **MET** × Current Weight × hours. A Set with its own time uses the MET of its Exercise. The rest of the Workout clock uses the strength MET (5.0).
- Built-in Exercises have a fixed MET. For a timed custom Exercise the user picks an **Effort**: Light, Moderate (default) or Vigorous.
- The user can replace the estimate by hand. Calories Burnt never changes the Calorie Target.
- One global switch, "Add Calories Burnt to calories left", decides if the calories left for a day include it. It is on by default. It also counts for the days on target.
- **Personal Records** per Exercise: heaviest weight, best **Estimated 1-Rep Max** (Epley: `kg × (1 + reps/30)`), most reps at a weight, highest single-Set Volume. For Assisted Bodyweight, the lowest assist weight is the record.
- A Workout gets a Personal Record when its heaviest weight for a Weight & Reps or Weighted Bodyweight Exercise beats every earlier Workout. The first result of an Exercise does not count.

## Phase 3 — Input extras

### Label scan
1. "Scan label" opens the camera at once. An explanation shows first only when the camera permission is missing.
2. The phone reads energy, protein, carbohydrates and fat, and the weight they are for. The photo is not saved or sent.
3. The user checks the numbers, which keep their exact values, and then saves the Food.
4. A failed scan shows a sheet with tips: "Try again", "Type it in" or the label-photo AI Prompt.

### Barcode
1. Scan → look up the barcode in local Foods first, then Open Food Facts (ADR 0003).
2. Not found, or no network → offer the label scan or manual entry.
3. Save the new Food locally with its barcode, so the next scan finds it offline.

### AI Prompts (see ADR 0001)
The label-photo and meal-photo screens have: the fixed prompt with a Copy button, a paste box, a strict JSON parse, and a screen to check the result before saving. The app never guesses at an invalid reply. The label screen lists each wrong field. The meal screen shows one message and "Copy prompt again".

**Label photo** (`repplate.label.v1`) — the AI only copies printed numbers. Indonesian labels give values per serving ("Takaran saji"), so the AI copies them per serving and the app converts to per 100 g:

```json
{
  "schema": "repplate.label.v1",
  "name": "string, as printed",
  "serving_size_g": 0,
  "per_serving": { "energy_kcal": 0, "protein_g": 0, "carbohydrate_g": 0, "sugar_g": 0, "fiber_g": 0, "fat_g": 0, "saturated_fat_g": 0, "sodium_mg": 0 }
}
```
A nutrient not printed is `null` (→ N/A).

**Meal photo** (`repplate.meal.v1`) — Low accuracy; food names in the local language:

```json
{
  "schema": "repplate.meal.v1",
  "items": [
    { "name": "nasi putih", "grams": 0, "per_100g": { "energy_kcal": 0, "protein_g": 0, "...": 0 } }
  ]
}
```

In both, every core nutrient must be there. An optional nutrient can be left out.

## Phase 4 — Review

### Weight log
- **Weight Entry**: date + kg.
- Trend = 7-day average weight.

### Weekly Review
- Week start day, review day and review time are all settings. Defaults: week starts Monday; review on Sunday at 19:00.
- A local notification opens the review.
- Eating: average daily kcal vs Calorie Target, average protein, share of High-accuracy entries, and the logged days on target (same rule as Food Stats). A nutrient is averaged only over days where every entry has a value.
- Training: number of Workouts, total time, Personal Records, total Volume.
- Weight: the trend at the start and at the end of the week, and the change.
- Skipped and fasting: Skipped Meal Slots, and the average fast when the Eating Window is on. A fast runs from the last entry of one day to the first of the next day, inside the week. Both days need an entry.
- "Copy prompt": an AI Prompt with the week's data, the Goal and the Goal Weight, that asks for next steps.

### Adaptive Calorie Target
- From the last 14 days, with ≥ 80 % of days logged and a weight trend over the whole period: real energy use ≈ average intake − (trend weight change kg × 7700) / days.
- The Weekly Review suggests a new Calorie Target. The app never changes it without the user's confirmation. A confirmed one counts as set by hand.

### Reminders
- Log food (two times a day) and log weight (one time a week). Both are off by default.

### Backup (see ADR 0002)
- Manual export to a file that the user saves and can share through the Android share menu. Import replaces all data, and also works at first setup.
- Automatic backup file after each Weekly Review, in a folder the user picks. The app writes it at its next start, or when the review opens.

## Licenses
- free-exercise-db: Unlicense (public domain).
- TKPI 2017: no license statement found. Fine for personal use; ask the Ministry of Health before any publication.
- Open Food Facts: ODbL; attribute in the About screen.
