# Rep & Plate — Specification

A personal Android app (Flutter) that tracks food and strength training, so one user can reach a body-weight Goal. Terms in **bold** are defined in [`GLOSSARY.md`](../GLOSSARY.md). Key decisions: [ADR 0001](adr/0001-ai-through-copy-paste.md) (AI through copy and paste), [ADR 0002](adr/0002-local-only-data.md) (local-only data).

## Scope

- One user, not published, Android only. iOS is out of scope.
- All data is local (Drift / SQLite). No account, no server, no sync.
- UI language: English. Food names follow the local language (Indonesian first).
- Units: kg, g, km, m, kcal. No unit setting.
- No AI API. AI is used only through **AI Prompts** that the user copies into their own AI chat.

### Out of scope

Social feed, followers, exercise videos, supersets, iOS, cloud sync, unit settings, open-ended micronutrient lists beyond the set below.

## Tech stack

| Concern | Choice |
|---|---|
| Database | Drift |
| State | Plain Flutter `ChangeNotifier` |
| Barcode | `mobile_scanner` |
| Notifications | `flutter_local_notifications` |
| Barcode lookup | Open Food Facts API (no key) |
| Food table | TKPI 2017, bundled offline |
| Exercise library | free-exercise-db (Unlicense), all 800+ exercises **with images**, bundled offline |

Test device: the user's own Android phone over USB.

## Phase 1 — Food

### Profile, Goal and Calorie Target
- Profile: sex, age, height, weight, activity level.
- Daily energy use = Mifflin-St Jeor BMR × activity factor.
- **Goal**: Lose, Maintain or Gain, with a rate in kg/week.
- **Calorie Target** = energy use ± (rate × 7700 kcal / 7). The user can override it.
- Macro targets (all editable): protein 2.0 g per kg body weight, fat 25 % of kcal, carbohydrates = the rest.

### Nutrients
- Core (always shown): energy (kcal), protein, carbohydrates, sugar, fiber, fat, saturated fat, sodium.
- Optional (shown when present): cholesterol, potassium, calcium, phosphorus, iron, zinc, copper, vitamin A, thiamin, riboflavin, niacin, vitamin C.
- A missing value is **N/A**, never 0. N/A values are left out of totals; a total that leaves out N/A values shows a marker, e.g. `1,200 mg · 3 N/A`.
- Note: TKPI has no sugar or saturated fat, so TKPI Foods show N/A for those.

### Food sources
- **TKPI** search by Indonesian name, offline.
- Manual entry: the user states whether the values come from a label or are an estimate.
- A **Food** stores nutrition per 100 g. A Food can have named **Servings** (e.g. `1 potong = 25 g`), each marked "weighed" or "guessed".

### Saved Meals and Recipes
- **Saved Meal**: a named group of Foods with amounts; adding it creates one Food Log Entry per Food.
- **Recipe**: raw ingredient Foods with weights + total cooked weight → a new Food with nutrition per 100 g of the cooked dish. The user then logs a weighed portion.

### Food Log
- **Food Log Entry**: date, time, **Meal Slot**, amount (g), and a **copy** of the nutrition values at log time. Editing a Food later does not change past entries, unless the user picks "apply to past entries".
- Meal Slots: Breakfast, Lunch, Dinner, Snack by default; the user can rename, add and remove them.
- Quick add: recent Foods, copy entries from another day.

### Accuracy Level
Every Food Log Entry has an **Accuracy Level** with a short reason:

| Level | When |
|---|---|
| High | Values from label, barcode, TKPI, or a Recipe of such Foods, **and** amount weighed (grams on a scale or a weighed Serving) |
| Medium | Good values but amount guessed (guessed Serving), or manual values marked as an estimate with a weighed amount |
| Low | AI meal-photo estimate, or estimate values with a guessed amount |

The day view shows: `1,850 kcal · 88 % from High-accuracy entries`.

## Phase 2 — Training

### Exercises
- Built-in library: all of free-exercise-db with images, plus custom **Exercises**.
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
| Weight & Distance | kg, m |

### Routines and Workouts
- **Routine**: a saved list of Exercises with target Sets.
- **Workout**: start empty or from a Routine; log each **Set** and tick it when done; the previous result is shown next to each Set.
- **Set Type**: Warm-up, Normal, Drop set, Failure. Warm-up Sets do not count toward Volume or Personal Records.
- Rest timer between Sets, with a notification while the app is in the background.
- Workout history per Workout and per Exercise.

### Measures
- **Volume** = Σ external kg × reps over non-warm-up Sets. Bodyweight and Assisted Sets add 0; bodyweight Exercises show total reps.
- Calories burned: an information-only MET estimate (MET × body kg × hours). It is **not** added to the Calorie Target.
- **Personal Records** per Exercise: heaviest weight, best estimated 1RM (Epley: `kg × (1 + reps/30)`), most reps at a weight, highest single-Set Volume. For Assisted Bodyweight, the lowest assist weight is the record.

## Phase 3 — Input extras

### Barcode
1. Scan → look up the barcode in local Foods first, then Open Food Facts.
2. Not found → offer the label-photo AI Prompt or manual entry.
3. Save the new Food locally with its barcode, so the next scan finds it offline.

### AI Prompts (see ADR 0001)
Each AI Prompt screen has: the fixed prompt with a Copy button, a paste box, a strict JSON parse, a field-level error list, and an edit screen before saving. The app never guesses at an invalid reply.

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

## Phase 4 — Review

### Weight log
- **Weight Entry**: date + kg.
- Trend = 7-day average weight; the Weekly Review compares this week's average with last week's.

### Weekly Review
- Week start day, review day and review time are all settings. Defaults: week starts Monday; review on Sunday at 19:00.
- A local notification opens the review.
- Content: number of Workouts, total Volume, average daily kcal vs Calorie Target, average protein, weight trend change, share of High-accuracy entries. Optional nutrients are averaged only over days where every entry has a value.
- "Copy prompt for AI coach": an AI Prompt filled with the week's data.

### Adaptive Calorie Target
- After ≥ 14 days with ≥ 80 % of days logged: real energy use ≈ average intake − (trend weight change kg × 7700) / days.
- The Weekly Review suggests a new Calorie Target. The app never changes it without the user's confirmation.

### Backup (see ADR 0002)
- Manual export and import of a backup file via the Android share menu.
- Automatic backup file after each Weekly Review, in a folder the user picks.

## Licenses
- free-exercise-db: Unlicense (public domain).
- TKPI 2017: no license statement found. Fine for personal use; ask the Ministry of Health before any publication.
- Open Food Facts: ODbL; attribute in the About screen.
