import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// Adds a Serving to [food], such as "1 potong = 25 g", or edits [serving]. Pops with the saved Serving.
class ServingFormScreen extends StatefulWidget {
  const ServingFormScreen({super.key, required this.app, required this.food, this.per100g, this.grams, this.serving});

  final AppLayer app;
  final Food food;

  /// Values that are typed in the Food form and not saved yet. Null: those of [food].
  final Nutrients? per100g;

  /// Weight to start with, such as the amount typed on the Log food screen.
  final double? grams;
  final Serving? serving;

  @override
  State<ServingFormScreen> createState() => _ServingFormScreenState();
}

class _ServingFormScreenState extends State<ServingFormScreen> {
  final _form = GlobalKey<ShadFormState>();
  late final _name = TextEditingController(text: widget.serving?.name);
  late final _grams = TextEditingController(
      text: plainNumber(widget.serving?.grams ?? widget.grams));
  late bool _weighed = widget.serving?.weighed ?? true;

  @override
  void dispose() {
    _name.dispose();
    _grams.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final nutrition = widget.app.nutrition;
    final name = _name.text.trim();
    final grams = parseNumber(_grams.text)!;
    final old = widget.serving;
    final Serving s;
    if (old == null) {
      s = await nutrition.addServing(widget.food, name, grams, weighed: _weighed);
    } else {
      await nutrition.updateServing(old.id, name, grams, weighed: _weighed);
      s = Serving(old.id, name, grams, _weighed);
    }
    if (mounted) Navigator.of(context).pop(s);
  }

  Future<void> _delete() async {
    final old = widget.serving!;
    final ok = await confirmDialog(context,
        title: 'Delete ${old.name}?', body: 'Entries already logged stay.', confirm: 'Delete', destructive: true);
    if (!ok) return;
    await widget.app.nutrition.deleteServing(old.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    _grams.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final kcal = (widget.per100g ?? widget.food.per100g)[Nutrient.energyKcal];
    final g = parseNumber(_grams.text);
    final name = _name.text.trim();
    return AppPage(
      title: widget.serving == null ? 'New serving' : 'Edit serving',
      close: true,
      footer: AppButton('Save serving', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text.rich(
              TextSpan(style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14), children: [
                const TextSpan(text: 'A serving size for '),
                TextSpan(text: widget.food.name, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                const TextSpan(text: ', so you can log it without weighing next time.'),
              ]),
            ),
            gap,
            appFormField('Name', _name,
                autofocus: true, placeholder: '1 potong', validator: (s) => s.trim().isEmpty ? 'Enter a name' : null),
            gap,
            appFormField('Weight', _grams, unit: 'g', keyboardType: decimalKeyboard, validator: (s) {
              final v = parseNumber(s);
              return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to ${thousands(10000)}' : null;
            }),
            gap,
            const Text('How you got the weight', style: AppText.label),
            const SizedBox(height: 6),
            AppSegmented<bool>(
              value: _weighed,
              semanticLabel: 'How you got the weight',
              options: const [(true, 'I weighed it'), (false, 'I guessed it')],
              onChanged: (v) => setState(() => _weighed = v),
            ),
            gap,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadius.input)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Flexible(child: Text(name.isEmpty ? 'This serving' : name, style: AppText.bodySmall.copyWith(fontSize: 14))),
                Text(kcal == null ? 'N/A' : (g == null ? '- kcal' : '≈ ${formatAmount(kcal * g / 100)} kcal'),
                    style: AppText.cardTitle.copyWith(fontSize: 14)),
              ]),
            ),
            if (widget.serving != null) ...[gap, DeleteRow('Delete serving', onTap: _delete)],
          ],
        ),
      ),
    );
  }
}
