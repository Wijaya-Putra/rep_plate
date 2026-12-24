# Rep & Plate

Rep & Plate is a personal Android app that tracks food and strength training in one place, toward one body-weight goal: lose, maintain or gain.

All data stays on the phone, with no account and no server. The one network request is the barcode lookup, which sends only the barcode number to Open Food Facts.

## Features

**Food**
- A daily calorie target from your profile and goal, with protein, carbs, fat and sugar
- A food diary with meal slots, saved foods, saved meals and quick calorie entries
- Three quick ways to add a food: scan its barcode, scan its nutrition label on the phone, or copy a prompt into your own AI chat with a photo of the meal
- Day, week and month statistics, and an optional eating window for fasting

**Training**
- More than 800 exercises with images, offline, plus your own
- Routines with rep ranges, supersets, set types and a rest timer
- The previous result beside each set, personal records and workout history

**Review**
- A weight log with a 7-day trend
- A weekly review of eating, training and weight, which can suggest a new calorie target
- Export, import and automatic backup files

## Install

Download the APK from the [latest release](https://github.com/Wijaya-Putra/rep_plate/releases/latest) and open it on a 64-bit ARM Android phone. The app is not in an app store.

## Built with

Flutter, Drift (SQLite), shadcn_ui, and Google ML Kit for the label scan.

The full specification is in [`docs/SPEC.md`](docs/SPEC.md), the vocabulary in [`GLOSSARY.md`](GLOSSARY.md) and the decisions in [`docs/adr/`](docs/adr/).

## Develop

1. `flutter pub get`
2. `dart run build_runner build` (regenerate Drift code after a table change)
3. `flutter test`
4. Connect the phone over USB with USB debugging on, then `flutter run`.

## Credits

- Exercises and images in `assets/exercises/`: [free-exercise-db](https://github.com/yuhonas/free-exercise-db) by yuhonas, public domain (Unlicense).
- Barcode lookup: [Open Food Facts](https://world.openfoodfacts.org), under the ODbL.
- Indonesian food data: TKPI 2017, from the Indonesian Ministry of Health.
