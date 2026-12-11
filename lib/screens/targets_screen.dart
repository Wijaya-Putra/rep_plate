import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';

const _labels = {
  Target.kcal: 'Calorie Target (kcal)',
  Target.proteinG: 'Protein (g)',
  Target.fatG: 'Fat (g)',
  Target.carbsG: 'Carbohydrates (g)',
};

int _value(DailyTargets t, Target k) => switch (k) {
      Target.kcal => t.kcal,
      Target.proteinG => t.proteinG,
      Target.fatG => t.fatG,
      Target.carbsG => t.carbsG,
    };

/// Shows the Calorie Target and macro targets on the Today screen. Tap to edit.
class TargetsSummary extends StatelessWidget {
  const TargetsSummary({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return FutureBuilder<DailyTargets?>(
      future: app.targets.today(),
      builder: (context, snapshot) {
        final t = snapshot.data;
        if (t == null) return const SizedBox.shrink();
        return InkWell(
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => TargetsScreen(app: app))),
          child: Column(children: [
            Text('Calorie Target', style: text.titleMedium),
            Text('${t.kcal} kcal', style: text.displayMedium),
            Text('Protein ${t.proteinG} g · Fat ${t.fatG} g · Carbohydrates ${t.carbsG} g',
                textAlign: TextAlign.center, style: text.bodyLarge),
          ]),
        );
      },
    );
  }
}

/// Edit each target. An empty field or the reset button uses the default.
class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen> {
  final _fields = {for (final k in Target.values) k: TextEditingController()};
  DailyTargets? _current;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await widget.app.targets.today();
    if (!mounted || t == null) return;
    setState(() {
      _current = t;
      for (final k in Target.values) {
        _fields[k]!.text = '${_value(t, k)}';
      }
    });
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _reset(Target k) async {
    await widget.app.targets.override(k, null);
    await _load();
  }

  Future<void> _save() async {
    final t = _current!;
    for (final k in Target.values) {
      final text = _fields[k]!.text.trim();
      final v = int.tryParse(text);
      if (text.isEmpty) {
        await widget.app.targets.override(k, null);
      } else if (v != null && v >= 0 && v != _value(t, k)) {
        await widget.app.targets.override(k, v);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = _current;
    return Scaffold(
      appBar: AppBar(title: const Text('Targets')),
      body: t == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final k in Target.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextField(
                      controller: _fields[k],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _labels[k],
                        helperText: t.overridden.contains(k) ? 'Set by hand' : 'Default',
                        suffixIcon: t.overridden.contains(k)
                            ? IconButton(
                                icon: const Icon(Icons.restart_alt),
                                tooltip: 'Reset to default',
                                onPressed: () => _reset(k),
                              )
                            : null,
                      ),
                    ),
                  ),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
    );
  }
}
