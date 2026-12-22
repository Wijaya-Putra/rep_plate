import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import '../targets.dart';
import 'ui.dart';

/// The typed values of a profile form: setup and "Profile and Goal".
class ProfileDraft {
  ProfileDraft([Profile? p])
      : sex = p?.sex ?? Sex.male,
        activity = p?.activity ?? ActivityLevel.moderate,
        goal = p?.goal ?? Goal.lose,
        photo = p?.photoBase64,
        name = TextEditingController(text: p?.name),
        age = TextEditingController(text: p?.ageYears.toString()),
        height = TextEditingController(text: plainNumber(p?.heightCm)),
        _currentKg = p?.weightKg,
        weight = TextEditingController(text: plainNumber(p?.weightKg)),
        rate = TextEditingController(text: plainNumber(p?.rateKgPerWeek ?? 0.5)),
        goalWeight = TextEditingController(text: plainNumber(p?.goalWeightKg));

  Sex sex;
  ActivityLevel activity;
  Goal goal;
  String? photo;

  /// The Current Weight, once there is a profile. The weight field opens with it.
  double? _currentKg;
  late String _currentText = plainNumber(_currentKg);
  final TextEditingController name, age, height, weight, rate, goalWeight;

  /// Puts the Current Weight in the weight field, unless the user already typed there.
  void showCurrentWeight(double kg) {
    final untouched = weight.text == _currentText;
    _currentKg = kg;
    _currentText = plainNumber(kg);
    if (untouched) weight.text = _currentText;
  }

  /// The weight as typed. An untouched field gives the exact Current Weight.
  double? get weightKg => weight.text == _currentText ? _currentKg : parseNumber(weight.text);

  /// The profile as typed so far, with [weightKg] as its weight, or null while a number is missing.
  Profile? profile() {
    final years = parseNumber(age.text), cm = parseNumber(height.text), kg = weightKg;
    final perWeek = goal == Goal.maintain ? 0.0 : parseNumber(rate.text);
    if (years == null || cm == null || kg == null || perWeek == null) return null;
    final typed = name.text.trim();
    return Profile(
        sex: sex,
        ageYears: years.round(),
        heightCm: cm,
        weightKg: kg,
        activity: activity,
        goal: goal,
        rateKgPerWeek: perWeek,
        name: typed.isEmpty ? null : typed,
        photoBase64: photo,
        goalWeightKg: goal == Goal.maintain ? null : parseNumber(goalWeight.text));
  }

  /// The error for the typed Goal Weight, or null when it is empty, fine, or not yet checkable.
  String? goalWeightProblem() {
    final g = parseNumber(goalWeight.text), kg = weightKg;
    if (goal == Goal.maintain || goalWeight.text.trim().isEmpty) return null;
    if (g == null || g < 30 || g > 300) return 'Enter a number from 30 to 300';
    return kg == null ? null : goalWeightError(goal, kg, g);
  }

  void dispose() {
    for (final c in [name, age, height, weight, rate, goalWeight]) {
      c.dispose();
    }
  }
}

/// A number input with a unit; accepts a value in [min, max]. The app layer does not check it again.
Widget unitField(TextEditingController c, String label, String unit, double min, double max, {String? placeholder}) =>
    ShadInputFormField(
      controller: c,
      label: Text(label, style: AppText.label),
      placeholder: placeholder == null ? null : Text(placeholder),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (s) {
        final v = parseNumber(s);
        return v == null || v < min || v > max ? 'Enter a number from ${plainNumber(min)} to ${plainNumber(max)}' : null;
      },
      trailing: Text(unit, style: AppText.bodySmall.copyWith(fontSize: 14)),
    );

/// The round profile photo, or [empty] without one.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto(this.photo, {super.key, required this.size, required this.empty});

  final String? photo;
  final double size;
  final Widget empty;

  Uint8List? get _bytes {
    try {
      return photo == null ? null : base64Decode(photo!);
    } on FormatException {
      return null; // from a damaged backup file
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
      child: bytes == null
          ? empty
          : Image.memory(bytes,
              width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => empty),
    );
  }
}

/// Photo, name, sex, age, height, weight and activity level. Put it in a [ShadForm].
class AboutFields extends StatelessWidget {
  const AboutFields({super.key, required this.draft, required this.nameLabel, required this.onChanged});

  final ProfileDraft draft;
  final String nameLabel;

  /// Called after a change that is not typed text.
  final VoidCallback onChanged;

  Future<void> _photo(BuildContext context) async {
    if (draft.photo != null) {
      final choice = await pickOne<String>(context, 'Photo', [('pick', 'Choose photo'), ('remove', 'Remove photo')],
          destructive: 'remove');
      if (choice == null) return;
      if (choice == 'remove') {
        draft.photo = null;
        onChanged();
        return;
      }
    }
    try {
      // Small, because the photo is part of the profile row and of every backup.
      final file = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      if (file == null) return;
      draft.photo = base64Encode(await file.readAsBytes());
    } catch (_) {
      if (context.mounted) showToast(context, "Couldn't open this photo.");
      return;
    }
    if (context.mounted) onChanged();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 14, children: [
          Semantics(
            button: true,
            label: draft.photo == null ? null : 'Change photo',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _photo(context),
              child: ProfilePhoto(
                draft.photo,
                size: 80,
                empty: Padding(
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Add photo', style: AppText.label.copyWith(color: AppColors.primaryDark))),
                ),
              ),
            ),
          ),
          Expanded(child: AppField(label: nameLabel, controller: draft.name, placeholder: 'What should we call you?')),
        ]),
        const SizedBox(height: 16),
        const Text('Sex', style: AppText.label),
        const SizedBox(height: 6),
        AppSegmented<Sex>(
          value: draft.sex,
          semanticLabel: 'Sex',
          onChanged: (s) {
            draft.sex = s;
            onChanged();
          },
          options: const [(Sex.male, 'Male'), (Sex.female, 'Female')],
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
          Expanded(child: unitField(draft.age, 'Age', 'yrs', 10, 120, placeholder: '29')),
          Expanded(child: unitField(draft.height, 'Height', 'cm', 100, 250, placeholder: '175')),
          Expanded(child: unitField(draft.weight, 'Weight', 'kg', 30, 300, placeholder: '78')),
        ]),
        const SizedBox(height: 16),
        const Text('Activity level', style: AppText.label),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, box) => ShadSelect<ActivityLevel>(
            initialValue: draft.activity,
            minWidth: box.maxWidth,
            maxWidth: box.maxWidth,
            selectedOptionBuilder: (context, a) =>
                Text(a.label, style: AppText.input, maxLines: 1, overflow: TextOverflow.ellipsis),
            options: [for (final a in ActivityLevel.values) ShadOption(value: a, child: Text(a.label))],
            onChanged: (a) {
              draft.activity = a!;
              onChanged();
            },
          ),
        ),
      ]);
}
