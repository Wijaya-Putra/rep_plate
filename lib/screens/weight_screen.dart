import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../database.dart';
import '../dates.dart';
import '../design.dart';
import '../format.dart';
import 'ui.dart';

/// "Mon 7", for the ends of the chart.
String _shortDay(DateTime d) => dayLabel(d).split(' ').take(2).join(' ');

/// Weight Entries with a chart of the 7-day average trend.
class WeightScreen extends StatelessWidget {
  const WeightScreen({super.key, required this.app});

  final AppLayer app;

  /// The sheet to log a Weight Entry, or to change [entry].
  Future<void> _edit(BuildContext context, [WeightEntry? entry]) async {
    final entries = await app.review.weightEntries();
    final kg = entry?.kg ?? await app.currentWeightKg();
    if (!context.mounted) return;
    await showAppSheet<void>(
        context, (_) => _WeightSheet(app: app, entry: entry, start: kg, last: entries.lastOrNull));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return AppPage(
      title: 'Measures',
      footer: AppButton('Log weight', icon: LucideIcons.plus, onPressed: () => _edit(context)),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder(
          future: Future.wait([app.review.weightEntries(), app.review.weightTrend()]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const AppLoading();
            final entries = snapshot.data![0] as List<WeightEntry>;
            final trend = snapshot.data![1] as List<TrendPoint>;
            if (entries.isEmpty) {
              return ListView(padding: const EdgeInsets.all(16), children: [
                AppCard(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                  child: Column(children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(LucideIcons.scale, size: 28, color: AppColors.primary),
                    ),
                    const SizedBox(height: 12),
                    const Text('No Weight Entries yet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    const Text('Log your weight to see the 7-day average and your progress toward your goal.',
                        style: TextStyle(fontSize: 14, height: 20 / 14, color: AppColors.inkMuted),
                        textAlign: TextAlign.center),
                  ]),
                ),
              ]);
            }
            return ListView(padding: const EdgeInsets.all(16), children: [
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(width: double.infinity, child: Wrap(crossAxisAlignment: WrapCrossAlignment.end, alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 8, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('7-day average', style: AppText.label),
                      const SizedBox(height: 2),
                      bigNumber(trend.last.kg.toStringAsFixed(1), ' kg', size: 40, unitSize: 40),
                    ]),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      const Text('Latest', style: AppText.bodySmall),
                      Text(formatKg(entries.last.kg), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ]),
                  ])),
                  if (trend.length > 1) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _TrendPainter(entries, trend, theme.colorScheme),
                      ),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(_shortDay(trend.first.date), style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                      Text(_shortDay(trend.last.date), style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: 4),
              const AppSectionLabel('Weight Entries'),
              AppGroup(children: [
                for (final e in entries.reversed)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 4),
                      child: Row(children: [
                        Expanded(child: Text(dayLabel(e.date), style: const TextStyle(fontSize: 15))),
                        Text(formatKg(e.kg), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        AppIconButton(
                          icon: LucideIcons.ellipsis,
                          tooltip: 'Options for ${dayLabel(e.date)}',
                          onPressed: () => _edit(context, e),
                        ),
                      ]),
                    ),
                  ),
              ]),
            ]);
          },
        ),
      ),
    );
  }
}

/// Daily entries as dots, the 7-day average as a line.
class _TrendPainter extends CustomPainter {
  _TrendPainter(this.entries, this.trend, this.colors);

  final List<WeightEntry> entries;
  final List<TrendPoint> trend;
  final ShadColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final first = trend.first.date, last = trend.last.date;
    final days = last.difference(first).inHours / 24;
    final kgs = entries.map((e) => e.kg);
    final lo = kgs.reduce((a, b) => a < b ? a : b) - 0.5;
    final hi = kgs.reduce((a, b) => a > b ? a : b) + 0.5;
    Offset at(DateTime d, double kg) => Offset(
          days == 0 ? 10 : 10 + (size.width - 20) * (d.difference(first).inHours / 24) / days,
          6 + (size.height - 12) * (hi - kg) / (hi - lo),
        );
    final dot = Paint()..color = colors.primary;
    for (final e in entries) {
      canvas.drawCircle(at(e.date, e.kg), 3.5, dot);
    }
    final path = Path()..moveTo(at(first, trend.first.kg).dx, at(first, trend.first.kg).dy);
    for (final p in trend.skip(1)) {
      final o = at(p.date, p.kg);
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = colors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.entries != entries || old.trend != trend;
}

/// Log or edit one Weight Entry: the weight with - and + buttons, and its date.
class _WeightSheet extends StatefulWidget {
  const _WeightSheet({required this.app, this.entry, this.start, this.last});

  final AppLayer app;
  final WeightEntry? entry;

  /// The weight the sheet opens with.
  final double? start;

  /// The newest Weight Entry, shown as a reference when you log one.
  final WeightEntry? last;

  @override
  State<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends State<_WeightSheet> {
  late final _kg = TextEditingController(text: plainNumber(widget.start));
  late DateTime _date = dateOnly(widget.entry?.date ?? DateTime.now());

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  static final _numberStyle = AppText.stat.copyWith(fontSize: 56, height: 1.2, leadingDistribution: TextLeadingDistribution.even);

  double? get _value => parseNumber(_kg.text);

  /// Adds [tenths] of a kg.
  void _step(int tenths) {
    final value = _value ?? widget.start;
    if (value != null) _kg.text = plainNumber(((value * 10).round() + tenths) / 10);
  }

  /// "today", "yesterday" or "Thu 10 Dec".
  String _when(DateTime d) {
    final now = DateTime.now();
    if (dateOnly(d) == dateOnly(now)) return 'today';
    if (dateOnly(d) == DateTime(now.year, now.month, now.day - 1)) return 'yesterday';
    return dayLabel(d);
  }

  Future<void> _save() async {
    final value = _value;
    // Same range as the profile form; the app layer does not re-check.
    if (value == null || value < 30 || value > 300) return showToast(context, 'Type a weight from 30 to 300 kg');
    final navigator = Navigator.of(context);
    final entry = widget.entry;
    if (entry == null) {
      await widget.app.review.logWeight(value, date: _date);
    } else {
      await widget.app.review.editWeight(entry.id, kg: value, date: _date);
    }
    navigator.pop();
  }

  Future<void> _delete() async {
    final entry = widget.entry!;
    final ok = await confirmDialog(context,
        title: 'Delete this Weight Entry?',
        body: '${formatKg(entry.kg)} on ${dayLabel(entry.date)}.',
        confirm: 'Delete',
        destructive: true);
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context);
    await widget.app.review.deleteWeight(entry.id);
    navigator.pop();
  }

  Widget _stepper(IconData icon, String label, int tenths) => Semantics(
        label: label,
        button: true,
        child: ShadIconButton.secondary(
          width: 56,
          height: 56,
          backgroundColor: AppColors.divider,
          foregroundColor: AppColors.ink,
          icon: Icon(icon, size: 24),
          onPressed: () => _step(tenths),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final last = widget.last;
    final today = dateOnly(DateTime.now());
    final day = _date == today ? 'Today' : dayLabel(_date);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
        Text(widget.entry == null ? 'Log weight' : 'Edit Weight Entry',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ShadButton.ghost(
          leading: const Icon(LucideIcons.calendar, size: 18, color: AppColors.primary),
          onPressed: () async {
            final picked = await pickDate(context, title: 'Date', initial: _date, first: DateTime(2000), last: today);
            if (picked != null && mounted) setState(() => _date = dateOnly(picked));
          },
          child: Text(day, style: const TextStyle(color: AppColors.primary, fontSize: 15)),
        ),
      ]),
      Row(children: [
        _stepper(LucideIcons.minus, '0.1 kg less', -1),
        Expanded(
          child: Semantics(
            label: 'Weight in kg',
            textField: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                // ShadInput has no baseline. The same number below it, not visible, gives the size and the baseline.
                Stack(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 80),
                      child: ExcludeSemantics(
                        child: ListenableBuilder(
                          listenable: _kg,
                          builder: (context, _) => Text(_kg.text.isEmpty ? ' ' : _kg.text,
                              maxLines: 1,
                              strutStyle: StrutStyle.fromTextStyle(_numberStyle, forceStrutHeight: true), // as EditableText has
                              style: _numberStyle.copyWith(color: AppColors.transparent)),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: ShadInput(
                      controller: _kg,
                      decoration: ShadDecoration.none,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      textAlign: TextAlign.center,
                      style: _numberStyle,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ]),
                const Text('kg', style: TextStyle(fontSize: 18, color: AppColors.inkMuted)),
              ]),
            ),
          ),
        ),
        _stepper(LucideIcons.plus, '0.1 kg more', 1),
      ]),
      if (widget.entry == null && last != null)
        Text('Last entry: ${formatKg(last.kg)} ${_when(last.date)}',
            textAlign: TextAlign.center, style: AppText.bodySmall.copyWith(fontSize: 14)),
      AppButton('Save', onPressed: _save),
      if (widget.entry != null)
        AppButton('Delete entry', kind: AppButtonKind.destructiveText, icon: LucideIcons.trash2, onPressed: _delete),
    ]);
  }
}
