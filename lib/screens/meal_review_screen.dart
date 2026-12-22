import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'food_form_screen.dart';
import 'food_log_screen.dart';
import 'ui.dart';

/// Check the Foods of a meal photo reply: change grams, remove one, add a missed one, choose the
/// Meal Slot. Saves them as Low accuracy entries and pops with true.
class MealReviewScreen extends StatefulWidget {
  const MealReviewScreen({super.key, required this.app, required this.items, this.day, this.slot, this.now});

  final AppLayer app;
  final List<MealItem> items;
  final DateTime? day;
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;

  @override
  State<MealReviewScreen> createState() => _MealReviewScreenState();
}

/// A Food of the list with its grams field.
typedef _Row = ({MealItem item, TextEditingController grams});

class _MealReviewScreenState extends State<MealReviewScreen> {
  late final _rows = [for (final i in widget.items) _row(i)];
  final _fields = <TextEditingController>[]; // Disposed with the screen, also those of removed rows.
  late final DateTime _now = widget.now ?? DateTime.now();
  List<MealSlot> _slots = [];
  late int? _slot = widget.slot;
  bool _saving = false;

  _Row _row(MealItem i) {
    final grams = TextEditingController(text: plainNumber(i.grams));
    _fields.add(grams);
    return (item: i, grams: grams);
  }

  String get _slotName => _slots.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  @override
  void initState() {
    super.initState();
    widget.app.foodLog.mealSlots().then((s) {
      if (mounted) setState(() => (_slots = s, _slot ??= defaultSlotFor(_now, s)));
    });
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  /// The energy of [r] at the typed grams; null when N/A.
  double? _kcal(_Row r) {
    final per100 = r.item.per100g[Nutrient.energyKcal];
    return per100 == null ? null : per100 * (parseNumber(r.grams.text) ?? 0) / 100;
  }

  /// Adds a saved Food, or one that the user types in the manual Food form.
  Future<void> _addMissed() async {
    final picks = await widget.app.foodLog.foodPicks();
    if (!mounted) return;
    var food = (food: null as Food?, grams: 100.0);
    if (picks.isNotEmpty) {
      final i = await pickOne<int>(context, 'Add food',
          [(-1, '+ New food'), for (final (i, p) in picks.indexed) (i, p.food.name)]);
      if (i == null || !mounted) return;
      if (i >= 0) food = (food: picks[i].food, grams: picks[i].grams);
    }
    final f = food.food ?? await pushScreen<Food>(context, FoodFormScreen(app: widget.app, save: 'Save food'));
    if (f == null || !mounted) return;
    setState(() => _rows.add(_row(MealItem(f.name, food.grams, f.per100g, foodId: f.id))));
  }

  Future<void> _pickSlot() async {
    final id = await pickOne<int>(context, 'Meal Slot', [for (final s in _slots) (s.id, s.name)], selected: _slot);
    if (id != null && mounted) setState(() => _slot = id);
  }

  Future<void> _save() async {
    if (_saving || _slot == null) return;
    final items = <MealItem>[];
    for (final r in _rows) {
      final grams = parseNumber(r.grams.text);
      if (grams == null || !(grams > 0 && grams <= 100000)) {
        return showToast(context, 'Enter grams above 0 for ${r.item.name}');
      }
      items.add(MealItem(r.item.name, grams, r.item.per100g, foodId: r.item.foodId));
    }
    _saving = true; // A second tap must not log the entries again.
    final d = widget.day ?? _now;
    await widget.app.mealPrompt
        .save(items, at: DateTime(d.year, d.month, d.day, _now.hour, _now.minute), slot: _slot!);
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _item(_Row r) {
    final kcal = _kcal(r);
    return ConstrainedBox(
      key: ObjectKey(r.grams),
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.item.name, style: AppText.body),
              const SizedBox(height: 2),
              Text(kcal == null ? 'N/A' : '${formatAmount(kcal)} kcal', style: AppText.bodySmall),
            ]),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: Semantics(
              label: '${r.item.name} amount in grams',
              child: ShadInput(
                controller: r.grams,
                keyboardType: decimalKeyboard,
                textAlign: TextAlign.right,
                onChanged: (_) => setState(() {}),
                trailing: const Text('g', style: AppText.bodySmall),
              ),
            ),
          ),
          AppIconButton(
              icon: LucideIcons.x,
              tooltip: 'Remove ${r.item.name}',
              color: AppColors.inkMuted,
              onPressed: () => setState(() => _rows.remove(r))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _rows.length;
    final energy = [for (final r in _rows) _kcal(r)];
    final na = energy.where((k) => k == null).length;
    return AppPage(
      title: 'Check meal photo',
      footer: AppButton('Save $count ${count == 1 ? 'entry' : 'entries'} to $_slotName',
          onPressed: count == 0 ? null : _save),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: AppColors.warningFaint, borderRadius: BorderRadius.circular(12)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.warningDeep),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  "Photo estimates can be off by a lot. Check each amount; they'll be saved as low-accuracy entries.",
                  style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14, color: AppColors.warningDarkInk)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        AppSectionLabel('Found $count ${count == 1 ? 'food' : 'foods'}'),
        const SizedBox(height: 6),
        AppGroup(children: [
          for (final r in _rows) _item(r),
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _addMissed,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerLeft,
                child: Text('+ Add a food it missed', style: AppText.cardTitle.copyWith(color: AppColors.primary)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        PickerField(label: 'Meal Slot', value: _slotName, onTap: _pickSlot),
        const SizedBox(height: 10),
        Row(children: [
          const Text('Total', style: AppText.cardTitle),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: AppStat(formatAmount(energy.fold(0.0, (t, k) => t + (k ?? 0))), unit: 'kcal', size: 30),
            ),
          ),
        ]),
        if (na > 0)
          Text('$na N/A left out', textAlign: TextAlign.right, style: AppText.caption),
      ]),
    );
  }
}
