import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../database.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return AppPage(
      title: 'Weight',
      fab: ShadIconButton(icon: const Icon(LucideIcons.plus), onPressed: () => _edit(context)),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder(
          future: Future.wait([app.review.weightEntries(), app.review.weightTrend()]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const AppLoading();
            final entries = snapshot.data![0] as List<WeightEntry>;
            final trend = snapshot.data![1] as List<TrendPoint>;
            if (entries.isEmpty) return const Center(child: Text('No Weight Entries yet'));
            return ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              if (trend.length > 1)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('7-day average: ${trend.last.kg.toStringAsFixed(1)} kg', style: theme.textTheme.large),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 180,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _TrendPainter(entries, trend, theme.colorScheme),
                      ),
                    ),
                  ]),
                ),
              for (final e in entries.reversed)
                AppTile(
                  title: '${e.kg} kg',
                  subtitle: _date(e.date),
                  onTap: () => _edit(context, e),
                  trailing: AppIconButton(
                    icon: LucideIcons.trash2,
                    tooltip: 'Delete Weight Entry',
                    onPressed: () => app.review.deleteWeight(e.id),
                  ),
                ),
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
          days == 0 ? 0 : size.width * (d.difference(first).inHours / 24) / days,
          size.height * (hi - kg) / (hi - lo),
        );
    final dot = Paint()..color = colors.mutedForeground;
    for (final e in entries) {
      canvas.drawCircle(at(e.date, e.kg), 2.5, dot);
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
