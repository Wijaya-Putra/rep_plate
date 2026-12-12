import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_layer.dart';
import 'database.dart';
import 'design.dart';
import 'screens/backup_screen.dart';
import 'screens/delete_data_screen.dart';
import 'screens/food_screen.dart';
import 'screens/home_screen.dart';
import 'screens/meal_slots_screen.dart';
import 'screens/profile_shortcuts.dart';
import 'screens/saved_meals_screen.dart';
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
      off: HttpOffClient(), restNotifier: AndroidRestNotifier(), reviewNotifier: reviewNotifier);
  app.weeklyReview.scheduleNext();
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
        home: AppShell(app: app),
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
          if (snapshot.connectionState == ConnectionState.done && profile != null) return HomeBody(app: app);
          return AppPage(
            title: 'Today',
            body: Center(
              child: snapshot.connectionState == ConnectionState.done
                  ? ShadButton(
                      onPressed: () => _editProfile(context, app, null),
                      child: const Text('Set up your profile and Goal'),
                    )
                  : const AppLoading(),
            ),
          );
        },
      ),
    );
  }
}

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
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                      child: const Icon(LucideIcons.user, size: 22, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Your profile', style: AppText.sectionTitle),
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
                  ('Saved Meals', LucideIcons.bookmark, () => SavedMealsScreen(app: app), false),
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
  void initState() {
    super.initState();
    for (final c in [_age, _height, _weight, _rate]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_age, _height, _weight, _rate]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The profile as typed so far, or null while a field is empty or not a number.
  Profile? _draft() {
    final age = _parse(_age.text), height = _parse(_height.text), weight = _parse(_weight.text);
    final rate = _goal == Goal.maintain ? 0.0 : _parse(_rate.text);
    if (age == null || height == null || weight == null || rate == null) return null;
    return Profile(
        sex: _sex,
        ageYears: age.round(),
        heightCm: height,
        weightKg: weight,
        activity: _activity,
        goal: _goal,
        rateKgPerWeek: rate);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await widget.app.saveProfile(_draft()!);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _unitField(TextEditingController c, String label, String unit, TextInputType type, double min, double max) =>
      ShadInputFormField(
        controller: c,
        label: Text(label, style: AppText.label),
        keyboardType: type,
        validator: _range(min, max),
        trailing: Text(unit, style: AppText.bodySmall.copyWith(fontSize: 14)),
      );

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);
    final draft = _draft();
    return AppPage(
      title: 'Profile and Goal',
      footer: AppButton('Save', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('About you', style: AppText.label),
            const SizedBox(height: 12),
            const Text('Sex', style: AppText.label),
            const SizedBox(height: 6),
            AppSegmented<Sex>(
              value: _sex,
              onChanged: (s) => setState(() => _sex = s),
              options: const [(Sex.male, 'Male'), (Sex.female, 'Female')],
            ),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
              Expanded(child: _unitField(_age, 'Age', 'yrs', TextInputType.number, 10, 120)),
              Expanded(child: _unitField(_height, 'Height', 'cm', decimal, 100, 250)),
              Expanded(child: _unitField(_weight, 'Weight', 'kg', decimal, 30, 300)),
            ]),
            const SizedBox(height: 12),
            const Text('Activity level', style: AppText.label),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, box) => ShadSelect<ActivityLevel>(
                initialValue: _activity,
                minWidth: box.maxWidth,
                maxWidth: box.maxWidth,
                selectedOptionBuilder: (context, a) => Text(a.label, overflow: TextOverflow.ellipsis),
                options: [for (final a in ActivityLevel.values) ShadOption(value: a, child: Text(a.label))],
                onChanged: (a) => setState(() => _activity = a!),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Goal', style: AppText.label),
            const SizedBox(height: 12),
            AppSegmented<Goal>(
              value: _goal,
              onChanged: (g) => setState(() => _goal = g),
              options: const [(Goal.lose, 'Lose'), (Goal.maintain, 'Maintain'), (Goal.gain, 'Gain')],
            ),
            if (_goal != Goal.maintain) ...[
              const SizedBox(height: 12),
              _unitField(_rate, 'Rate', 'kg per week', decimal, 0.05, 1.5),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration:
                  BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(AppRadius.input)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('New Calorie Target',
                    style: AppText.cardTitle.copyWith(fontSize: 14, color: _targetInk)),
                Text(draft == null ? '—' : '${thousands(draft.calorieTarget)} kcal',
                    style: AppText.sectionTitle.copyWith(color: _targetInk)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// The mockup text color on the primary tint; not a shared token.
const _targetInk = Color(0xFF1E3A8A);
