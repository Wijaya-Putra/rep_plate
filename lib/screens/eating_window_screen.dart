import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../eating_window/eating_window.dart';
import '../format.dart';
import 'ui.dart';

/// Turn the Eating Window on or off, pick a preset, and set its start and end. No timer, no alert.
class EatingWindowScreen extends StatefulWidget {
  const EatingWindowScreen({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for the current time.
  final DateTime? now;

  @override
  State<EatingWindowScreen> createState() => _EatingWindowScreenState();
}

class _EatingWindowScreenState extends State<EatingWindowScreen> {
  bool? _custom; // null: follow the stored length

  AppLayer get app => widget.app;

  Future<int?> _pickMinute(int minute) async {
    final t = await pickTime(context, DateTime(2000, 1, 1, minute ~/ 60, minute % 60));
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _pickLength(EatingWindow w) async {
    final hours = await pickOne<int>(context, 'Eating length', [for (var h = 1; h < 24; h++) (h, '$h h')],
        selected: w.length % 60 == 0 ? w.length ~/ 60 : null);
    if (hours != null) await app.settings.save(eatingWindow: w.withLength(hours * 60));
  }

  Widget _timeRow(String title, int minute, VoidCallback onTap) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
            child: Row(children: [
              Expanded(child: Text(title, style: AppText.body)),
              Text(clockText(minute), style: AppText.stat.copyWith(fontSize: 24)),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.inkFaint),
            ]),
          ),
        ),
      );

  Widget _timeline(EatingWindow w, DateTime now, DateTime? last) {
    final fasting = last == null ? null : now.difference(last);
    Widget bar(double from, double to) => Positioned.fill(
        child: FractionallySizedBox(
            alignment: Alignment(to - from >= 1 ? 0 : from / (1 - (to - from)) * 2 - 1, 0),
            widthFactor: to - from,
            child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(7)))));
    final s = w.start / EatingWindow.day, e = (w.start + w.length) / EatingWindow.day;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Now', style: AppText.label),
        const SizedBox(height: 2),
        Text.rich(TextSpan(style: AppText.stat.copyWith(fontSize: 32), children: [
          TextSpan(text: fasting == null ? 'No fast yet' : 'Fasting ${fastingText(fasting)}'),
          if (last != null) TextSpan(text: ' since ${clockText(last.hour * 60 + last.minute)}', style: AppText.bodySmall),
        ])),
        const SizedBox(height: 8),
        Container(
          key: const Key('timeline'),
          height: 14,
          decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(7)),
          child: Stack(children: [
            if (e <= 1) bar(s, e) else ...[bar(s, 1), bar(0, e - 1)],
          ]),
        ),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final h in ['00:00', '06:00', '12:00', '18:00', '24:00']) Text(h, style: AppText.caption.copyWith(fontSize: 11)),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Eating Window',
        body: LiveQuery<(AppSettings, DateTime?)>(
          listenable: app,
          load: () async {
            final now = widget.now ?? DateTime.now();
            return (await app.settings.read(), await app.foodLog.lastEatenBefore(now));
          },
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data == null) return const AppLoading();
            final (s, last) = data;
            final w = s.eatingWindow;
            final custom = _custom ?? w.preset == EatingPreset.custom;
            final selected = custom ? EatingPreset.custom : w.preset;
            return ListView(padding: const EdgeInsets.all(16), children: [
              AppGroup(children: [
                MergeSemantics(
                  child: AppTile(
                      title: 'Eating Window',
                      subtitle: 'Show fasting hours on Food',
                      trailing: ShadSwitch(
                          value: s.eatingWindowOn, onChanged: (v) => app.settings.save(eatingWindowOn: v)),
                      onTap: () => app.settings.save(eatingWindowOn: !s.eatingWindowOn)),
                ),
              ]),
              const SizedBox(height: 12),
              const Text('Preset', style: AppText.label),
              const SizedBox(height: 6),
              AppSegmented<EatingPreset>(
                semanticLabel: 'Preset',
                value: selected,
                options: [for (final p in EatingPreset.values) (p, p.label)],
                onChanged: (p) async {
                  setState(() => _custom = p == EatingPreset.custom);
                  if (p.length != null) await app.settings.save(eatingWindow: w.withLength(p.length!));
                },
              ),
              const SizedBox(height: 12),
              AppGroup(children: [
                _timeRow('Eating starts', w.start, () async {
                  final m = await _pickMinute(w.start);
                  if (m != null) await app.settings.save(eatingWindow: w.withStart(m));
                }),
                _timeRow('Eating ends', w.end, () async {
                  final m = await _pickMinute(w.end);
                  if (m != null) await app.settings.save(eatingWindow: w.withEnd(m));
                }),
                if (custom) AppTile(title: 'Eating length', subtitle: '${w.length ~/ 60} h', onTap: () => _pickLength(w)),
              ]),
              const SizedBox(height: 12),
              Text(
                  'Move one time and the other moves with it. The window stays ${w.length ~/ 60} h long. '
                  'The app never blocks an entry outside the window.',
                  style: AppText.bodySmall.copyWith(height: 18 / 13)),
              // The fast is only shown while the feature is on.
              if (s.eatingWindowOn) ...[
                const SizedBox(height: 12),
                _timeline(w, widget.now ?? DateTime.now(), last),
              ],
            ]);
          },
        ),
      );
}
