import 'package:material_ui/material_ui.dart';

import 'app_layer.dart';
import 'database.dart';
import 'screens/about_screen.dart';
import 'screens/backup_screen.dart';
import 'screens/exercises_screen.dart';
import 'screens/food_log_screen.dart';
import 'screens/meal_prompt_screen.dart';
import 'screens/meal_slots_screen.dart';
import 'screens/saved_meals_screen.dart';
import 'screens/targets_screen.dart';
import 'screens/weekly_review_screen.dart';
import 'screens/weight_screen.dart';
import 'review/android_review_notifier.dart';
import 'training/android_rest_notifier.dart';
import 'screens/workout_screen.dart';

final _navigator = GlobalKey<NavigatorState>();
final _messenger = GlobalKey<ScaffoldMessengerState>();

void main() {
  late final AppLayer app; // the notifier callback needs app before it exists
  void openReview() => _navigator.currentState
      ?.push(MaterialPageRoute<void>(builder: (_) => WeeklyReviewScreen(app: app)));
  final reviewNotifier = AndroidReviewNotifier(openReview);
  app = AppLayer(AppDatabase(),
      off: HttpOffClient(), restNotifier: AndroidRestNotifier(), reviewNotifier: reviewNotifier);
  app.weeklyReview.scheduleNext();
  app.autoBackup.runIfDue().then((warning) {
    if (warning != null) _messenger.currentState?.showSnackBar(SnackBar(content: Text(warning)));
  });
  runApp(RepPlateApp(app: app));
  // A tap on the notification can start the app from cold; open the review once the first frame exists.
  WidgetsBinding.instance.endOfFrame
      .then((_) => reviewNotifier.launchedByNotification())
      .then((tapped) => tapped ? openReview() : null);
}

class RepPlateApp extends StatelessWidget {
  const RepPlateApp({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigator,
      scaffoldMessengerKey: _messenger,
      title: 'Rep & Plate',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: TodayScreen(app: app),
    );
  }
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.app});

  final AppLayer app;

  void _editProfile(BuildContext context, Profile? current) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(app: app, initial: current),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder<Profile?>(
        future: app.profile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Today'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.timer),
                  tooltip: 'Workouts',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => WorkoutsScreen(app: app),
                  )),
                ),
                IconButton(
                  icon: const Icon(Icons.fitness_center),
                  tooltip: 'Exercises',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ExercisesScreen(app: app),
                  )),
                ),
                IconButton(
                  icon: const Icon(Icons.restaurant_menu),
                  tooltip: 'Meal Slots',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => MealSlotsScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.photo_camera),
                  tooltip: 'Meal photo AI Prompt',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => MealPromptScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.bookmark),
                  tooltip: 'Saved Meals',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => SavedMealsScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.monitor_weight),
                  tooltip: 'Weight',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => WeightScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.event_note),
                  tooltip: 'Weekly Review',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => WeeklyReviewScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.backup),
                  tooltip: 'Backup',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => BackupScreen(app: app))),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline),
                  tooltip: 'About',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
                ),
                if (profile != null)
                  IconButton(
                    icon: const Icon(Icons.person),
                    tooltip: 'Edit profile and Goal',
                    onPressed: () => _editProfile(context, profile),
                  ),
              ],
            ),
            floatingActionButton: profile == null ? null : LogFoodButton(app: app),
            body: Center(
              child: switch (snapshot.connectionState) {
                ConnectionState.done when profile == null => FilledButton(
                    onPressed: () => _editProfile(context, null),
                    child: const Text('Set up your profile and Goal'),
                  ),
                ConnectionState.done => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    children: [
                      TargetsSummary(app: app),
                      const SizedBox(height: 24),
                      TodayFoodSection(app: app),
                    ],
                  ),
                _ => const CircularProgressIndicator(),
              },
            ),
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.app, this.initial});

  final AppLayer app;
  final Profile? initial;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late Sex _sex = widget.initial?.sex ?? Sex.male;
  late ActivityLevel _activity = widget.initial?.activity ?? ActivityLevel.moderate;
  late Goal _goal = widget.initial?.goal ?? Goal.lose;
  late final _age = TextEditingController(text: widget.initial?.ageYears.toString());
  late final _height = TextEditingController(text: _formatNumber(widget.initial?.heightCm));
  late final _weight = TextEditingController(text: _formatNumber(widget.initial?.weightKg));
  late final _rate =
      TextEditingController(text: _formatNumber(widget.initial?.rateKgPerWeek) ?? '0.5');

  static String? _formatNumber(double? v) => v?.toString().replaceAll(RegExp(r'\.0$'), '');

  static double? _parse(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

  /// Accepts a number in [min, max]. The form is the only input path for now; the app layer does not re-check.
  static FormFieldValidator<String> _range(double min, double max) => (s) {
        final v = _parse(s);
        return v == null || v < min || v > max ? 'Enter a number from $min to $max' : null;
      };

  @override
  void dispose() {
    for (final c in [_age, _height, _weight, _rate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await widget.app.saveProfile(Profile(
      sex: _sex,
      ageYears: _parse(_age.text)!.round(),
      heightCm: _parse(_height.text)!,
      weightKg: _parse(_weight.text)!,
      activity: _activity,
      goal: _goal,
      rateKgPerWeek: _goal == Goal.maintain ? 0 : _parse(_rate.text)!,
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile and Goal')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<Sex>(
              segments: const [
                ButtonSegment(value: Sex.male, label: Text('Male')),
                ButtonSegment(value: Sex.female, label: Text('Female')),
              ],
              selected: {_sex},
              onSelectionChanged: (s) => setState(() => _sex = s.first),
            ),
            gap,
            TextFormField(
              controller: _age,
              decoration: const InputDecoration(labelText: 'Age (years)'),
              keyboardType: TextInputType.number,
              validator: _range(10, 120),
            ),
            gap,
            TextFormField(
              controller: _height,
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: _range(100, 250),
            ),
            gap,
            TextFormField(
              controller: _weight,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: _range(30, 300),
            ),
            gap,
            DropdownButtonFormField<ActivityLevel>(
              initialValue: _activity,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Activity level'),
              items: [
                for (final a in ActivityLevel.values)
                  DropdownMenuItem(value: a, child: Text(a.label)),
              ],
              onChanged: (a) => setState(() => _activity = a!),
            ),
            gap,
            SegmentedButton<Goal>(
              segments: const [
                ButtonSegment(value: Goal.lose, label: Text('Lose')),
                ButtonSegment(value: Goal.maintain, label: Text('Maintain')),
                ButtonSegment(value: Goal.gain, label: Text('Gain')),
              ],
              selected: {_goal},
              onSelectionChanged: (s) => setState(() => _goal = s.first),
            ),
            if (_goal != Goal.maintain) ...[
              gap,
              TextFormField(
                controller: _rate,
                decoration: const InputDecoration(labelText: 'Rate (kg per week)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _range(0.05, 1.5),
              ),
            ],
            gap,
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
