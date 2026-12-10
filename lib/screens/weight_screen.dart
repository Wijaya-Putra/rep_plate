import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import '../database.dart';

/// Weight Entries with a chart of the 7-day average trend.
class WeightScreen extends StatelessWidget {
  const WeightScreen({super.key, required this.app});

  final AppLayer app;

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _edit(BuildContext context, [WeightEntry? entry]) async {
    final kg = TextEditingController(text: entry?.kg.toString());
    var date = entry?.date ?? DateTime.now();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? 'Log weight' : 'Edit Weight Entry'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: kg,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            TextButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(_date(date)),
              onPressed: () async {
                final picked = await showDatePicker(
                    context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime.now());
                if (picked != null) setState(() => date = picked);
              },
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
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
    return Scaffold(
      appBar: AppBar(title: const Text('Weight')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Log weight',
        onPressed: () => _edit(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder(
          future: Future.wait([app.review.weightEntries(), app.review.weightTrend()]),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final entries = snapshot.data![0] as List<WeightEntry>;
            final trend = snapshot.data![1] as List<TrendPoint>;
            if (entries.isEmpty) return const Center(child: Text('No Weight Entries yet'));
            return ListView(children: [
              if (trend.length > 1)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('7-day average: ${trend.last.kg.toStringAsFixed(1)} kg',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 180,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _TrendPainter(entries, trend, Theme.of(context).colorScheme),
                      ),
                    ),
                  ]),
                ),
              for (final e in entries.reversed)
                ListTile(
                  title: Text('${e.kg} kg'),
                  subtitle: Text(_date(e.date)),
                  onTap: () => _edit(context, e),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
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
  final ColorScheme colors;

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
    final dot = Paint()..color = colors.outline;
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
