import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// Adds a Serving to [food], such as "1 potong = 25 g". Pops with the new Serving.
class ServingFormScreen extends StatefulWidget {
  const ServingFormScreen({super.key, required this.app, required this.food});

  final AppLayer app;
  final Food food;

  @override
  State<ServingFormScreen> createState() => _ServingFormScreenState();
}

class _ServingFormScreenState extends State<ServingFormScreen> {
  final _form = GlobalKey<ShadFormState>();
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
    return AppPage(
      title: 'New Serving of ${widget.food.name}',
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ShadInputFormField(
              controller: _name,
              autofocus: true,
              label: const Text('Name'),
              placeholder: const Text('1 potong'),
              validator: (s) => s.trim().isEmpty ? 'Enter a name' : null,
            ),
            gap,
            ShadInputFormField(
              controller: _grams,
              label: const Text('Weight (g)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (s) {
                final v = parseNumber(s);
                return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to 10000' : null;
              },
            ),
            gap,
            ShadTabs<bool>(
              value: _weighed,
              onChanged: (v) => setState(() => _weighed = v),
              tabs: const [
                ShadTab(value: true, child: Text('I weighed it')),
                ShadTab(value: false, child: Text('I guessed it')),
              ],
            ),
            gap,
            ShadButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
