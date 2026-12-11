import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_layer.dart';
import 'database.dart';
import 'screens/backup_screen.dart';
import 'screens/food_log_screen.dart';
import 'screens/meal_prompt_screen.dart';
import 'screens/meal_slots_screen.dart';
import 'screens/profile_shortcuts.dart';
import 'screens/saved_meals_screen.dart';
import 'screens/targets_screen.dart';
import 'training/android_rest_notifier.dart';
import 'screens/workout_screen.dart';

void main() {
  runApp(RepPlateApp(app: AppLayer(AppDatabase(), restNotifier: AndroidRestNotifier())));
}

class RepPlateApp extends StatelessWidget {
  const RepPlateApp({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: 'Rep & Plate',
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: const ShadBlueColorScheme.light(),
      ),
      home: AppShell(app: app),
    );
  }
}

/// Bottom tabs. Each tab keeps its state while hidden.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.app});

  final AppLayer app;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _tabs = [
    ('Home', LucideIcons.house),
    ('Food', LucideIcons.utensils),
    ('Workout', LucideIcons.dumbbell),
    ('Profile', LucideIcons.user),
  ];

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Scaffold(
      // HeroMode: hidden tabs each have a FAB with the default Hero tag, which breaks page pushes.
      body: IndexedStack(index: _index, children: [
        for (final (i, tab) in [
          HomeTab(app: app),
          FoodTab(app: app),
          WorkoutTab(app: app),
          ProfileTab(app: app),
        ].indexed)
          HeroMode(enabled: i == _index, child: tab),
      ]),
      bottomNavigationBar: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ActiveWorkoutBar(app: app),
          Row(children: [
          for (final (i, (label, icon)) in _tabs.indexed)
            Expanded(
              child: ShadButton.ghost(
                height: 56,
                onPressed: () => setState(() => _index = i),
                foregroundColor: i == _index ? ShadTheme.of(context).colorScheme.primary : null,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 20),
                  Text(label),
                ]),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

void _editProfile(BuildContext context, AppLayer app, Profile? current) =>
    _push(context, ProfileScreen(app: app, initial: current));

/// Today's targets and food. Rebuilds on profile changes, not on every data change.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: app.profileChanges,
      builder: (context, _, _) => FutureBuilder<Profile?>(
        future: app.profile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          return Scaffold(
            appBar: AppBar(title: const Text('Today')),
            floatingActionButton: profile == null ? null : LogFoodButton(app: app),
            body: Center(
              child: switch (snapshot.connectionState) {
                ConnectionState.done when profile == null => FilledButton(
                    onPressed: () => _editProfile(context, app, null),
                    child: const Text('Set up your profile and Goal'),
                  ),
                ConnectionState.done => ListenableBuilder(
                    listenable: app,
                    builder: (context, _) => ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      children: [
                        TargetsSummary(app: app),
                        const SizedBox(height: 24),
                        TodayFoodSection(app: app),
                      ],
                    ),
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

class _MenuTab extends StatelessWidget {
  const _MenuTab({required this.title, required this.items});

  final String title;
  final List<(String, IconData, Widget Function())> items;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(children: [
          for (final (label, icon, screen) in items)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => _push(context, screen()),
            ),
        ]),
      );
}

class FoodTab extends StatelessWidget {
  const FoodTab({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => _MenuTab(title: 'Food', items: [
        ('Meal Slots', LucideIcons.utensils, () => MealSlotsScreen(app: app)),
        ('Meal photo AI Prompt', LucideIcons.camera, () => MealPromptScreen(app: app)),
        ('Saved Meals', LucideIcons.bookmark, () => SavedMealsScreen(app: app)),
      ]);
}

/// Workouts list, with a shortcut to Exercises.
class WorkoutTab extends StatelessWidget {
  const WorkoutTab({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => WorkoutsScreen(app: app);
}

/// Goal summary, 2x2 shortcut grid and settings list. Rebuilds on profile changes only.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    final grid = <(String, IconData, Widget Function())>[
      ('Statistics', LucideIcons.chartColumn, () => const StatisticsPage()),
      ('Exercises', LucideIcons.dumbbell, () => const ExercisesShortcutPage()),
      ('Measures', LucideIcons.scale, () => const MeasuresPage()),
      ('Calendar', LucideIcons.calendar, () => const CalendarPage()),
    ];
    final settings = <(String, IconData, Widget Function())>[
      ('Profile and Goal', LucideIcons.user, () => _ProfileLoader(app: app)),
      ('Calorie Target', LucideIcons.target, () => TargetsScreen(app: app)),
      ('Meal Slots', LucideIcons.utensils, () => MealSlotsScreen(app: app)),
      ('Saved Meals', LucideIcons.bookmark, () => SavedMealsScreen(app: app)),
      ('Backup', LucideIcons.archive, () => BackupScreen(app: app)),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ValueListenableBuilder<int>(
        valueListenable: app.profileChanges,
        builder: (context, _, _) => FutureBuilder<Profile?>(
          future: app.profile(),
          builder: (context, snapshot) {
            final p = snapshot.data;
            return ListView(padding: const EdgeInsets.all(16), children: [
              ShadCard(
                title: const Text('Your Goal'),
                description: Text(p == null
                    ? 'Not set yet'
                    : '${p.goal.name[0].toUpperCase()}${p.goal.name.substring(1)}'
                        '${p.goal == Goal.maintain ? '' : ' ${p.rateKgPerWeek} kg per week'}'
                        ' · ${p.calorieTarget} kcal per day'),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  for (final (label, icon, page) in grid)
                    GestureDetector(
                      onTap: () => _push(context, page()),
                      child: ShadCard(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Icon(icon), const SizedBox(height: 8), Text(label)]),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final (label, icon, screen) in settings)
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => _push(context, screen()),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Loads the cached profile, then shows the edit form.
class _ProfileLoader extends StatelessWidget {
  const _ProfileLoader({required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => FutureBuilder<Profile?>(
        future: app.profile(),
        builder: (context, s) => s.connectionState == ConnectionState.done
            ? ProfileScreen(app: app, initial: s.data)
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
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
