import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_layer.dart';
import 'database.dart';
import 'format.dart';
import 'design.dart';
import 'reminders/android_reminder_notifier.dart';
import 'screens/backup_screen.dart';
import 'screens/delete_data_screen.dart';
import 'screens/food_screen.dart';
import 'screens/home_screen.dart';
import 'screens/meal_slots_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_fields.dart';
import 'screens/profile_shortcuts.dart';
import 'screens/foods_screen.dart';
import 'screens/eating_window_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/targets_screen.dart' show TargetsScreen, thousands;
import 'screens/ui.dart';
import 'screens/weekly_review_screen.dart';
import 'review/android_review_notifier.dart';
import 'training/android_rest_notifier.dart';
import 'screens/workout_screen.dart';
import 'screens/workout_tab.dart';

export 'screens/workout_tab.dart' show WorkoutTab;

final _navigator = GlobalKey<NavigatorState>();

void main() {
  late final AppLayer app; // the notifier callback needs app before it exists
  void openReview() {
    final context = _navigator.currentContext;
    if (context != null) pushScreen<void>(context, WeeklyReviewScreen(app: app));
  }

  final reviewNotifier = AndroidReviewNotifier(openReview);
  app = AppLayer(AppDatabase(),
      off: HttpOffClient(),
      restNotifier: AndroidRestNotifier(),
      reviewNotifier: reviewNotifier,
      reminderNotifier: AndroidReminderNotifier());
  // One after the other: Android refuses two permission requests at the same time.
  app.weeklyReview.scheduleNext().then((_) => app.reminders.schedule());
  runApp(RepPlateApp(app: app));
  // The warning needs the first frame: the toaster lives inside the app.
  WidgetsBinding.instance.endOfFrame.then((_) async {
    final warning = await app.autoBackup.runIfDue();
    final context = _navigator.currentContext;
    if (warning != null && context != null && context.mounted) showToast(context, warning);
  });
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
    return LiveQuery<AppSettings>(
      listenable: app.settingsChanges,
      load: app.settings.read,
      builder: (context, settings) => ShadApp(
        navigatorKey: _navigator,
        title: 'Rep & Plate',
        theme: appTheme(weekStartDay: settings.data?.weekStartDay ?? DateTime.monday),
        builder: appBuilder,
        // Setup until there is a profile. A save or a restore moves on by itself.
        home: ValueListenableBuilder<int>(
          valueListenable: app.profileChanges,
          builder: (context, _, _) => FutureBuilder<Profile?>(
            future: app.profile(),
            builder: (context, p) {
              if (p.data != null) return AppShell(app: app);
              // A failed read keeps the splash: setup must not write over a profile that it could not read.
              return p.connectionState == ConnectionState.done && !p.hasError
                  ? WelcomeScreen(app: app)
                  : const SplashScreen();
            },
          ),
        ),
      ),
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
                HomeBody(app: app),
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
                        child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(icon, size: 22, color: i == _index ? AppColors.primary : AppColors.inkMuted),
                          const SizedBox(height: 3),
                          Text(label,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: i == _index ? AppColors.primary : AppColors.inkMuted)),
                        ])),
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

/// Goal card and the settings groups. Rebuilds on any data change so "kg now" stays current.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.app});

  final AppLayer app;

  Future<(Profile?, int?, double?)> _load() async =>
      (await app.profile(), await app.calorieTarget(), await app.currentWeightKg());

  static String _kg(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    Widget group(List<(String, IconData, Widget Function(), bool)> rows) => AppGroup(children: [
          for (final (label, icon, screen, destructive) in rows)
            AppTile(title: label, icon: icon, destructive: destructive, onTap: () => _push(context, screen())),
        ]);
    return AppPage(
      title: 'Profile',
      actions: [
        AppIconButton(
            icon: LucideIcons.settings, tooltip: 'Settings', onPressed: () => _push(context, SettingsScreen(app: app))),
      ],
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<(Profile?, int?, double?)>(
          future: _load(),
          builder: (context, snapshot) {
            final (p, kcal, kg) = snapshot.data ?? (null, null, null);
            final goal = p == null
                ? 'Not set yet'
                : '${p.goal.name[0].toUpperCase()}${p.goal.name.substring(1)}'
                    '${p.goal == Goal.maintain ? '' : ' ${p.rateKgPerWeek} kg per week'}';
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Row(children: [
                    ProfilePhoto(
                      p?.photoBase64,
                      size: 52,
                      empty: const Icon(LucideIcons.user, size: 22, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p?.name ?? 'Your profile', style: AppText.sectionTitle),
                        if (p != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Text(
                                '${p.sex == Sex.male ? 'Male' : 'Female'} · ${p.ageYears} yrs · ${_kg(p.heightCm)} cm',
                                style: AppText.bodySmall),
                          ),
                      ]),
                    ),
                    GestureDetector(
                      onTap: () => _editProfile(context, app, p),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text('Edit', style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                    ),
                  ]),
                ),
                GestureDetector(
                  onTap: () => _editProfile(context, app, p),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.stat)),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: AppColors.card),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Your Goal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(goal, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                            ),
                            if (p != null && kcal != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                    '${thousands(kcal)} kcal per day${kg == null ? '' : ' · ${_kg(kg)} kg now'}',
                                    style: const TextStyle(fontSize: 14)),
                              ),
                          ]),
                        ),
                        const SizedBox(width: 14),
                        const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.card),
                      ]),
                    ),
                  ),
                ),
                const Text('Progress', style: AppText.label),
                group([
                  ('Statistics', LucideIcons.chartColumn, () => StatisticsPage(app: app), false),
                  ('Measures', LucideIcons.scale, () => MeasuresPage(app: app), false),
                  ('Calendar', LucideIcons.calendar, () => CalendarPage(app: app), false),
                ]),
                const Text('Food and Goal', style: AppText.label),
                group([
                  ('Profile and Goal', LucideIcons.user, () => _ProfileLoader(app: app), false),
                  ('Calorie Target', LucideIcons.target, () => TargetsScreen(app: app), false),
                  ('Meal Slots', LucideIcons.slidersVertical, () => MealSlotsScreen(app: app), false),
                  ('Eating Window', LucideIcons.clock, () => EatingWindowScreen(app: app), false),
                  ('Foods', LucideIcons.apple, () => FoodsScreen(app: app), false),
                  ('Weekly Review', LucideIcons.calendarCheck, () => WeeklyReviewScreen(app: app), false),
                ]),
                const Text('Your data', style: AppText.label),
                group([
                  ('Backup', LucideIcons.cloudDownload, () => BackupScreen(app: app), false),
                  ('Delete data', LucideIcons.trash2, () => DeleteDataScreen(app: app), true),
                ]),
              ]),
            );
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
  late final _draft = ProfileDraft(widget.initial);
  final _sugar = TextEditingController();

  late final Future<void> _loaded;

  /// The Calorie Target that the user set by hand. A profile change does not change it.
  int? _kcalByHand;

  void _refresh() => setState(() {});

  Future<void> _load() async {
    final kg = await widget.app.currentWeightKg();
    final targets = await widget.app.targets.today();
    if (!mounted) return;
    if (kg != null) _draft.showCurrentWeight(kg);
    setState(() => _kcalByHand = targets != null && targets.overridden.contains(Target.kcal) ? targets.kcal : null);
  }

  @override
  void initState() {
    super.initState();
    _loaded = _load();
    widget.app.settings.read().then((s) {
      if (mounted) _sugar.text = '${s.sugarTargetG}';
    });
    for (final c in [_draft.age, _draft.height, _draft.weight, _draft.rate, _draft.goalWeight]) {
      c.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _draft.dispose();
    _sugar.dispose();
    super.dispose();
  }

  /// The typed Sugar Target, or null when it is not a whole number from 1 to 500.
  int? get _sugarTarget {
    final v = int.tryParse(_sugar.text.trim());
    return v == null || v < 1 || v > 500 ? null : v;
  }

  Future<void> _save() async {
    await _loaded; // else the Current Weight is unknown
    if (!mounted) return;
    if (!_form.currentState!.validate()) return;
    final settings = widget.app.settings;
    final sugar = _sugarTarget!;
    await widget.app.editProfile(_draft.profile()!);
    if (sugar != (await settings.read()).sugarTargetG) await settings.save(sugarTargetG: sugar);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft.profile();
    final finish = draft == null || _draft.goalWeightProblem() != null ? null : finishDate(draft, DateTime.now());
    return AppPage(
      title: 'Profile and Goal',
      footer: AppButton('Save', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('About you', style: AppText.label),
              const SizedBox(height: 12),
              AboutFields(draft: _draft, nameLabel: 'Name', onChanged: _refresh),
              const SizedBox(height: 20),
              const Text('Goal', style: AppText.label),
              const SizedBox(height: 12),
              AppSegmented<Goal>(
                value: _draft.goal,
                onChanged: (g) => setState(() => _draft.goal = g),
                options: const [(Goal.lose, 'Lose'), (Goal.maintain, 'Maintain'), (Goal.gain, 'Gain')],
              ),
              if (_draft.goal != Goal.maintain) ...[
                const SizedBox(height: 12),
                unitField(_draft.rate, 'Rate', 'kg per week', 0.05, 1.5),
                const SizedBox(height: 12),
                ShadInputFormField(
                  controller: _draft.goalWeight,
                  label: const Text('Goal Weight (optional)', style: AppText.label),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (_) => _draft.goalWeightProblem(),
                  trailing: Text('kg', style: AppText.bodySmall.copyWith(fontSize: 14)),
                ),
                if (finish != null) ...[
                  const SizedBox(height: 6),
                  Text('Estimated finish ${longDate(finish)}', style: AppText.bodySmall),
                ],
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration:
                    BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(AppRadius.input)),
                child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
                  Text(_kcalByHand == null ? 'New Calorie Target' : 'Calorie Target (set by hand)',
                      style: AppText.cardTitle.copyWith(fontSize: 14, color: AppColors.primaryInk)),
                  Text(draft == null ? '—' : '${thousands(_kcalByHand ?? draft.calorieTarget)} kcal',
                      style: AppText.sectionTitle.copyWith(color: AppColors.primaryInk)),
                ]),
              ),
              const SizedBox(height: 12),
              ShadInputFormField(
                controller: _sugar,
                label: const Text('Sugar Target (daily limit)', style: AppText.label),
                keyboardType: TextInputType.number,
                validator: (_) => _sugarTarget == null ? 'Enter a whole number from 1 to 500' : null,
                trailing: Text('g', style: AppText.bodySmall.copyWith(fontSize: 14)),
              ),
              const SizedBox(height: 6),
              Text('A limit, not a goal. Sugar turns amber when you pass it. Default $defaultSugarTargetG g.',
                  style: AppText.bodySmall.copyWith(height: 18 / 13)),
            ],
          ),
        ),
      ),
    );
  }
}

// The mockup text color on the primary tint; not a shared token.
