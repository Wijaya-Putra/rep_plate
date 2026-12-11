import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../database.dart';
import '../design.dart';
import 'format_home.dart';
import 'ui.dart';

/// Weight Entries with a chart of the 7-day average trend.
class WeightScreen extends StatelessWidget {
  const WeightScreen({super.key, required this.app});

  final AppLayer app;

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _edit(BuildContext context, [WeightEntry? entry]) async {
    final kg = TextEditingController(text: entry?.kg.toString());
    var date = entry?.date ?? DateTime.now();
    final saved = await showShadDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog(
          title: Text(entry == null ? 'Log weight' : 'Edit Weight Entry'),
          actions: [
            ShadButton.outline(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ShadButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ShadInput(
              controller: kg,
              autofocus: true,
              placeholder: const Text('Weight (kg)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 8),
            ShadButton.ghost(
              leading: const Icon(LucideIcons.calendar),
              child: Text(_date(date)),
              onPressed: () async {
                final picked = await pickDate(context,
                    title: 'Date', initial: date, first: DateTime(2000), last: DateTime.now());
                if (picked != null) setState(() => date = picked);
              },
            ),
          ]),
        ),
      ),
    );
    // No kg.dispose(): the dialog's exit animation still uses the controller; it is garbage-collected.
    final value = double.tryParse(kg.text.trim().replaceAll(',', '.'));
    // Same range as the profile form; the app layer does not re-check.
    if (saved != true || value == null || value < 30 || value > 300) return;
    if (entry == null) {
      await app.review.logWeight(value, date: date);
    } else {
      await app.review.editWeight(entry.id, kg: value, date: date);
    }
  }

  Future<void> _options(BuildContext context, WeightEntry e) => showAppSheet<void>(
        context,
        (sheet) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppButton('Edit', kind: AppButtonKind.outline, onPressed: () {
            Navigator.pop(sheet);
            _edit(context, e);
          }),
          const SizedBox(height: 8),
          AppButton('Delete Weight Entry', kind: AppButtonKind.destructive, onPressed: () {
            Navigator.pop(sheet);
            app.review.deleteWeight(e.id);
          }),
        ]),
      );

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
            if (entries.isEmpty) return const Center(child: Text('No Weight Entries yet'));
            return ListView(padding: const EdgeInsets.all(16), children: [
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('7-day average', style: AppText.label),
                      const SizedBox(height: 2),
                      bigNumber(trend.last.kg.toStringAsFixed(1), ' kg', size: 40, unitSize: 40),
                    ]),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      const Text('Latest', style: AppText.bodySmall),
                      Text('${entries.last.kg} kg', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ]),
                  ]),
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
                      Text(dayLabel(trend.first.date), style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                      Text(dayLabel(trend.last.date), style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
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
                        Text('${e.kg} kg', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        AppIconButton(
                          icon: LucideIcons.ellipsis,
                          tooltip: 'Options for ${dayLabel(e.date)}',
                          onPressed: () => _options(context, e),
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
