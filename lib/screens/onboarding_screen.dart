import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'app_logo.dart';
import 'import_backup.dart';
import 'profile_fields.dart';
import 'ui.dart';

const _heading = TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.52, color: AppColors.ink);

/// Shown while the app reads the profile.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const AnnotatedRegion<SystemUiOverlayStyle>(
        value: lightStatusIcons,
        child: ColoredBox(
          color: AppColors.primary,
          child: SizedBox.expand(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              // On blue, the blue square of the logo does not show: only the white dumbbell and plate.
              AppLogo(size: 120),
              SizedBox(height: 12),
              Text('Rep & Plate', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.white)),
            ]),
          ),
        ),
      );
}

/// White page of the first launch: [header], scrolling [child], pinned [footer].
class _SetupPage extends StatelessWidget {
  const _SetupPage({this.header, required this.child, required this.footer, this.center = false});

  final Widget? header;
  final Widget child;
  final Widget footer;
  final bool center;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.card,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ?header,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: center ? box.maxHeight : 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [child],
                      ),
                    ),
                  ),
                ),
              ),
              AppBottomBar(child: footer),
            ]),
          ),
        ),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    Widget point(IconData icon, String text) => Row(children: [
          AppIconChip(icon, size: 36),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppText.body)),
        ]);
    return _SetupPage(
      center: true,
      footer: Column(mainAxisSize: MainAxisSize.min, spacing: 8, children: [
        AppButton('Get started', onPressed: () => pushScreen<void>(context, AboutYouScreen(app: app))),
        AppButton('I have a backup file', kind: AppButtonKind.text, onPressed: () => importBackup(context, app)),
      ]),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 16, children: [
          const AppLogo(size: 80),
          Text('Rep & Plate', style: _heading.copyWith(fontSize: 32)),
          Text('Log what you eat and what you lift, in one place. Everything stays on this phone.',
              style: AppText.body.copyWith(fontSize: 16, color: AppColors.inkMuted)),
          point(LucideIcons.utensils, 'Scan labels or snap a meal'),
          point(LucideIcons.dumbbell, 'Log sets like you do in the gym'),
          point(LucideIcons.target, 'A daily Calorie Target for your goal'),
        ]),
      ),
    );
  }
}

/// Back button and the two step dots.
Widget _stepHeader(BuildContext context, int step) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 0, 6),
        child: AppIconButton(
            icon: LucideIcons.chevronLeft, tooltip: 'Back', onPressed: () => Navigator.of(context).maybePop()),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Semantics(
          label: 'Step $step of 2',
          child: Row(spacing: 6, children: [
            for (final i in [1, 2])
              Container(
                width: i == step ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                    color: i <= step ? AppColors.primary : AppColors.handle,
                    borderRadius: BorderRadius.circular(4)),
              ),
          ]),
        ),
      ),
    ]);

/// Setup step 1.
class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  final _form = GlobalKey<ShadFormState>();
  final _draft = ProfileDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _next() {
    if (!_form.currentState!.validate()) return;
    pushScreen<void>(context, GoalScreen(app: widget.app, draft: _draft));
  }

  @override
  Widget build(BuildContext context) => _SetupPage(
        header: _stepHeader(context, 1),
        footer: AppButton('Next', onPressed: _next),
        child: ShadForm(
          key: _form,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('About you', style: _heading),
              const SizedBox(height: 4),
              Text('Used only to work out your Calorie Target.',
                  style: AppText.body.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 16),
              AboutFields(draft: _draft, nameLabel: 'Your name', onChanged: () => setState(() {})),
            ]),
          ),
        ),
      );
}

/// Setup step 2: saves the profile.
class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key, required this.app, required this.draft});

  final AppLayer app;

  /// Step 1 filled it; this screen does not own it.
  final ProfileDraft draft;

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  ProfileDraft get draft => widget.draft;

  Future<void> _start() async {
    await widget.app.saveProfile(draft.profile()!);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = targetsFor(draft.profile()!);
    return _SetupPage(
      header: _stepHeader(context, 2),
      footer: AppButton('Start tracking', onPressed: _start),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text("What's your goal?", style: _heading),
          const SizedBox(height: 16),
          AppSegmented<Goal>(
            value: draft.goal,
            semanticLabel: 'Goal',
            onChanged: (g) => setState(() => draft.goal = g),
            options: const [(Goal.lose, 'Lose'), (Goal.maintain, 'Maintain'), (Goal.gain, 'Gain')],
          ),
          if (draft.goal != Goal.maintain) ...[
            const SizedBox(height: 16),
            const Text('Rate', style: AppText.label),
            const SizedBox(height: 6),
            AppSegmented<String>(
              value: draft.rate.text,
              semanticLabel: 'Rate',
              onChanged: (r) => setState(() => draft.rate.text = r),
              options: const [('0.25', '0.25 kg'), ('0.5', '0.5 kg'), ('0.75', '0.75 kg')],
            ),
            const SizedBox(height: 6),
            const Text('per week', style: AppText.bodySmall),
          ],
          const SizedBox(height: 16),
          AppHeroCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('YOUR CALORIE TARGET',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.78)),
              bigNumber(thousands(t.kcal), ' kcal / day', size: 56, unitSize: 20, color: AppColors.white),
              const SizedBox(height: 6),
              Text(
                  'Protein ${t.proteinG} g · Carbs ${t.carbsG} g · Fat ${t.fatG} g. You can change this any time in Profile.',
                  style: const TextStyle(fontSize: 14)),
            ]),
          ),
        ]),
      ),
    );
  }
}
