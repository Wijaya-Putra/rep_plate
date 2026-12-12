import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_form_screen.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// Shows the numbers read from a label. Hard-to-read values are highlighted. Pops with the new Food.
class ScanReviewScreen extends StatefulWidget {
  const ScanReviewScreen({super.key, required this.app, required this.scan, this.hasText = true});

  final AppLayer app;
  final LabelScan scan;

  /// False when recognition found no text at all.
  final bool hasText;

  @override
  State<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends State<ScanReviewScreen> {
  final _name = TextEditingController();
  late final _per = TextEditingController(text: formatAmount(widget.scan.perG));
  late final _fields = {
    ScanField.energy: _controller(widget.scan.energyKcal),
    ScanField.protein: _controller(widget.scan.proteinG),
    ScanField.carbs: _controller(widget.scan.carbsG),
    ScanField.fat: _controller(widget.scan.fatG),
  };
  final _fixed = <ScanField>{};

  TextEditingController _controller(double? v) => TextEditingController(text: v == null ? '' : formatAmount(v));

  @override
  void dispose() {
    _name.dispose();
    _per.dispose();
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _use() async {
    final per = parseNumber(_per.text);
    if (per == null || per <= 0) return showToast(context, 'Per must be a number above 0');
    final scan = LabelScan(
      perG: per,
      energyKcal: parseNumber(_fields[ScanField.energy]!.text),
      proteinG: parseNumber(_fields[ScanField.protein]!.text),
      carbsG: parseNumber(_fields[ScanField.carbs]!.text),
      fatG: parseNumber(_fields[ScanField.fat]!.text),
    );
    final draft = Food(0, _name.text.trim(), FoodSource.label, scan.toPer100g());
    final food = await pushScreen<Food>(context, FoodFormScreen(app: widget.app, draft: draft));
    if (food != null && mounted) Navigator.of(context).pop(food);
  }

  Widget _field(ScanField f, String label, String unit) {
    final hard = widget.scan.hard.contains(f) && !_fixed.contains(f);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(hard ? '$label · check this' : label,
          style: AppText.label.copyWith(color: hard ? AppColors.warningInk : null)),
      const SizedBox(height: 6),
      ShadInput(
        controller: _fields[f],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) {
          if (hard) setState(() => _fixed.add(f));
        },
        decoration: hard
            ? ShadDecoration(
                color: const Color(0xFFFFFBEB),
                border: ShadBorder.all(color: AppColors.warning, width: 2, radius: BorderRadius.circular(AppRadius.input)))
            : null,
        trailing: Text(unit, style: AppText.body.copyWith(fontSize: 14, color: AppColors.inkMuted, fontWeight: FontWeight.w400)),
      ),
    ]);
  }

  /// Energy as a large number with "kcal", as in the mockup. Still editable.
  Widget _energy() {
    final hard = widget.scan.hard.contains(ScanField.energy) && !_fixed.contains(ScanField.energy);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(hard ? 'Energy · check this' : 'Energy',
          style: AppText.label.copyWith(color: hard ? AppColors.warningInk : null)),
      const SizedBox(height: 4),
      ShadInput(
        controller: _fields[ScanField.energy],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: AppText.stat.copyWith(fontSize: 40, height: 44 / 40, color: AppColors.ink),
        onChanged: (_) {
          if (hard) setState(() => _fixed.add(ScanField.energy));
        },
        decoration: hard
            ? ShadDecoration(
                color: const Color(0xFFFFFBEB),
                border: ShadBorder.all(color: AppColors.warning, width: 2, radius: BorderRadius.circular(AppRadius.input)))
            : ShadDecoration(color: AppColors.page, border: ShadBorder.none),
        constraints: const BoxConstraints(minHeight: 56),
        trailing: Text('kcal', style: AppText.body.copyWith(color: AppColors.inkMuted)),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final anyHard = widget.scan.hard.any((f) => !_fixed.contains(f));
    final ok = widget.hasText && widget.scan.hard.length < ScanField.values.length;
    return AppPage(
      title: 'Check label',
      actions: [
        AppButton('Retake', kind: AppButtonKind.text, expand: false, onPressed: () => Navigator.of(context).pop()),
      ],
      footer: AppButton('Use these numbers', onPressed: _use),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: ok ? AppColors.successTint : AppColors.warningTint, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Icon(ok ? LucideIcons.check : LucideIcons.triangleAlert,
                size: 20, color: ok ? AppColors.success : AppColors.warningInk),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                ok
                    ? 'Label read. Check the numbers before saving.'
                    : 'The label was not read. Retake the photo, or type the numbers.',
                style: AppText.bodySmall.copyWith(color: ok ? const Color(0xFF14532D) : AppColors.warningInk),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        AppField(label: 'Name', controller: _name, placeholder: 'Name this food'),
        const SizedBox(height: 14),
        AppField(
            label: 'Per',
            controller: _per,
            unit: 'g',
            keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        const SizedBox(height: 14),
        _energy(),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _field(ScanField.protein, 'Protein', 'g')),
          const SizedBox(width: 8),
          Expanded(child: _field(ScanField.carbs, 'Carbs', 'g')),
          const SizedBox(width: 8),
          Expanded(child: _field(ScanField.fat, 'Fat', 'g')),
        ]),
        if (anyHard) ...[
          const SizedBox(height: 14),
          Text('The highlighted value was hard to read. Tap it to fix it.', style: AppText.bodySmall.copyWith(color: AppColors.inkMuted)),
        ],
      ]),
    );
  }
}
