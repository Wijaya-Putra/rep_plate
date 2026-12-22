import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import '../main.dart' show ProfileScreen;
import 'ui.dart';

/// 2150 -> "2,150".
String thousands(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

/// The Calorie Target: use the suggestion or type one. Macros follow the Calorie Target.
class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen> {
  final _kcal = TextEditingController();
  DailyTargets? _suggested;
  bool _byHand = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final suggested = await widget.app.targets.suggested();
    final current = await widget.app.targets.today();
    if (!mounted || suggested == null || current == null) return;
    setState(() {
      _suggested = suggested;
      _byHand = current.overridden.contains(Target.kcal);
      _kcal.text = '${current.kcal}';
    });
  }

  @override
  void dispose() {
    _kcal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = int.tryParse(_kcal.text.trim());
    if (_byHand && (v == null || v <= 0)) {
      showToast(context, 'Enter the Calorie Target as a whole number above 0.');
      return;
    }
    final targets = widget.app.targets;
    await targets.override(Target.kcal, _byHand ? v : null);
    // The screen no longer sets macros by hand: they follow the Calorie Target.
    for (final t in [Target.proteinG, Target.fatG, Target.carbsG]) {
      await targets.override(t, null);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _editProfile() async {
    final profile = await widget.app.profile();
    if (!mounted) return;
    await pushScreen<void>(context, ProfileScreen(app: widget.app, initial: profile));
    await _load();
  }

  Widget _macro(String label, int g) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.caption),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('$g g', style: AppText.stat.copyWith(fontSize: 24, height: 26 / 24)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = _suggested;
    return AppPage(
      title: 'Calorie Target',
      footer: s == null ? null : AppButton('Save', onPressed: _save),
      body: s == null
          ? const AppLoading()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Suggested from your profile and Goal', style: AppText.label),
                    const SizedBox(height: 4),
                    Text.rich(TextSpan(
                      style: AppText.stat.copyWith(fontSize: 44, height: 46 / 44),
                      children: [
                        TextSpan(text: '${thousands(s.kcal)} '),
                        TextSpan(
                            text: 'kcal per day',
                            style: AppText.body.copyWith(fontSize: 16, color: AppColors.inkMuted)),
                      ],
                    )),
                    Container(
                      margin: const EdgeInsets.only(top: 14),
                      padding: const EdgeInsets.only(top: 14),
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
                      child: Row(spacing: 10, children: [
                        _macro('Protein', s.proteinG),
                        _macro('Carbs', s.carbsG),
                        _macro('Fat', s.fatG),
                      ]),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editProfile,
                      child: Container(
                        height: 44,
                        margin: const EdgeInsets.only(top: 6),
                        alignment: Alignment.centerLeft,
                        child: Text('Change profile or Goal',
                            style: AppText.cardTitle.copyWith(fontSize: 14, color: AppColors.primary)),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                const Text('Calorie Target', style: AppText.label),
                const SizedBox(height: 6),
                AppSegmented<bool>(
                  value: _byHand,
                  onChanged: (v) => setState(() {
                    _byHand = v;
                    if (!v) _kcal.text = '${s.kcal}';
                  }),
                  options: const [(false, 'Use suggested'), (true, 'Set by hand')],
                ),
                const SizedBox(height: 12),
                AppField(
                  label: 'Calorie Target',
                  controller: _kcal,
                  unit: 'kcal per day',
                  keyboardType: TextInputType.number,
                  readOnly: !_byHand,
                ),
                const SizedBox(height: 12),
                Text('Protein stays the same. Fat and carbs follow your calories.',
                    style: AppText.bodySmall.copyWith(height: 18 / 13)),
              ],
            ),
    );
  }
}
