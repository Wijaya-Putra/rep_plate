import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_layer.dart';
import 'database.dart';
import 'design.dart';
import 'screens/backup_screen.dart';
import 'screens/food_log_screen.dart';
import 'screens/food_screen.dart';
import 'screens/home_screen.dart';
import 'screens/meal_slots_screen.dart';
import 'screens/profile_shortcuts.dart';
import 'screens/saved_meals_screen.dart';
import 'screens/targets_screen.dart';
import 'screens/ui.dart';
import 'training/android_rest_notifier.dart';
import 'screens/workout_screen.dart';
import 'screens/workout_tab.dart';

export 'screens/workout_tab.dart' show WorkoutTab;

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
      theme: appTheme(),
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
    return ColoredBox(
      color: ShadTheme.of(context).colorScheme.background,
      child: Column(children: [
        // The bottom bar handles the bottom inset, so the pages do not.
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: IndexedStack(index: _index, children: [
              for (final (i, tab) in [
                HomeTab(app: app),
                FoodTab(app: app),
                WorkoutTab(app: app),
                ProfileTab(app: app),
              ].indexed)
                HeroMode(enabled: i == _index, child: tab),
            ]),
          ),
        ),
        SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ActiveWorkoutBar(app: app),
            Container(
              height: 64,
              decoration: const BoxDecoration(
                  color: AppColors.card, border: Border(top: BorderSide(color: AppColors.border))),
              child: Row(children: [
                for (final (i, (label, icon)) in _tabs.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == _index,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _index = i),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(icon, size: 22, color: i == _index ? AppColors.primary : AppColors.inkMuted),
                          const SizedBox(height: 3),
                          Text(label,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: i == _index ? AppColors.primary : AppColors.inkMuted)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

void _push(BuildContext context, Widget screen) => pushScreen<void>(context, screen);

void _editProfile(BuildContext context, AppLayer app, Profile? current) =>
    _push(context, ProfileScreen(app: app, initial: current));

/// Today, weekly chart and recent Workouts. Rebuilds on profile changes, not on every data change.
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
          return AppPage(
            title: 'Today',
            fab: profile == null ? null : LogFoodButton(app: app),
            body: Center(
              child: switch (snapshot.connectionState) {
                ConnectionState.done when profile == null => ShadButton(
                    onPressed: () => _editProfile(context, app, null),
                    child: const Text('Set up your profile and Goal'),
                  ),
                ConnectionState.done => HomeBody(app: app),
                _ => const AppLoading(),
              },
            ),
          );
        },
      ),
    );
  }
}

/// Goal summary, 2x2 shortcut grid and settings list. Rebuilds on profile changes only.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    final grid = <(String, IconData, Widget Function())>[
      ('Statistics', LucideIcons.chartColumn, () => StatisticsPage(app: app)),
      ('Exercises', LucideIcons.dumbbell, () => ExercisesShortcutPage(app: app)),
      ('Measures', LucideIcons.scale, () => MeasuresPage(app: app)),
      ('Calendar', LucideIcons.calendar, () => CalendarPage(app: app)),
    ];
    final settings = <(String, IconData, Widget Function())>[
      ('Profile and Goal', LucideIcons.user, () => _ProfileLoader(app: app)),
      ('Calorie Target', LucideIcons.target, () => TargetsScreen(app: app)),
      ('Meal Slots', LucideIcons.utensils, () => MealSlotsScreen(app: app)),
      ('Saved Meals', LucideIcons.bookmark, () => SavedMealsScreen(app: app)),
      ('Backup', LucideIcons.archive, () => BackupScreen(app: app)),
    ];
    return AppPage(
      title: 'Profile',
      body: ValueListenableBuilder<int>(
        valueListenable: app.profileChanges,
        builder: (context, _, _) => FutureBuilder<Profile?>(
          future: app.profile(),
          builder: (context, snapshot) {
            final p = snapshot.data;
            return ListView(padding: const EdgeInsets.all(16), children: [
              ShadCard(
                title: const Text('Your Goal'),
                description: Text(p?.goalSummary ?? 'Not set yet'),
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
                ShadItem(
                  media: Icon(icon),
                  title: Text(label),
                  actions: const Icon(LucideIcons.chevronRight),
                  onPressed: () => _push(context, screen()),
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
            : const AppLoading(),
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
  final _form = GlobalKey<ShadFormState>();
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
  static String? Function(String) _range(double min, double max) => (s) {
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
    return AppPage(
      title: 'Profile and Goal',
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ShadTabs<Sex>(
              value: _sex,
              onChanged: (s) => setState(() => _sex = s),
              tabs: const [
                ShadTab(value: Sex.male, child: Text('Male')),
                ShadTab(value: Sex.female, child: Text('Female')),
              ],
            ),
            gap,
            ShadInputFormField(
              controller: _age,
              label: const Text('Age (years)'),
              keyboardType: TextInputType.number,
              validator: _range(10, 120),
            ),
            gap,
            ShadInputFormField(
              controller: _height,
              label: const Text('Height (cm)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: _range(100, 250),
            ),
            gap,
            ShadInputFormField(
              controller: _weight,
              label: const Text('Weight (kg)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: _range(30, 300),
            ),
            gap,
            const Text('Activity level'),
            const SizedBox(height: 4),
            ShadSelect<ActivityLevel>(
              initialValue: _activity,
              minWidth: 200,
              selectedOptionBuilder: (context, a) => Text(a.label),
              options: [for (final a in ActivityLevel.values) ShadOption(value: a, child: Text(a.label))],
              onChanged: (a) => setState(() => _activity = a!),
            ),
            gap,
            ShadTabs<Goal>(
              value: _goal,
              onChanged: (g) => setState(() => _goal = g),
              tabs: const [
                ShadTab(value: Goal.lose, child: Text('Lose')),
                ShadTab(value: Goal.maintain, child: Text('Maintain')),
                ShadTab(value: Goal.gain, child: Text('Gain')),
              ],
            ),
            if (_goal != Goal.maintain) ...[
              gap,
              ShadInputFormField(
                controller: _rate,
                label: const Text('Rate (kg per week)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _range(0.05, 1.5),
              ),
            ],
            gap,
            ShadButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
