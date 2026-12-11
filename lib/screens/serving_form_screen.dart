import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_log_screen.dart';

/// Adds a Serving to [food], such as "1 potong = 25 g". Pops with the new Serving.
class ServingFormScreen extends StatefulWidget {
  const ServingFormScreen({super.key, required this.app, required this.food});

  final AppLayer app;
  final Food food;

  @override
  State<ServingFormScreen> createState() => _ServingFormScreenState();
}

class _ServingFormScreenState extends State<ServingFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _grams = TextEditingController();
  bool _weighed = true;

  @override
  void dispose() {
    _name.dispose();
    _grams.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final s = await widget.app.nutrition
        .addServing(widget.food, _name.text.trim(), parseNumber(_grams.text)!, weighed: _weighed);
    if (mounted) Navigator.of(context).pop(s);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text('New Serving of ${widget.food.name}')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name', hintText: '1 potong'),
              validator: (s) => (s ?? '').trim().isEmpty ? 'Enter a name' : null,
            ),
            gap,
            TextFormField(
              controller: _grams,
              decoration: const InputDecoration(labelText: 'Weight (g)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (s) {
                final v = parseNumber(s);
                return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to 10000' : null;
              },
            ),
            gap,
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('I weighed it')),
                ButtonSegment(value: false, label: Text('I guessed it')),
              ],
              selected: {_weighed},
              onSelectionChanged: (s) => setState(() => _weighed = s.first),
            ),
            gap,
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
