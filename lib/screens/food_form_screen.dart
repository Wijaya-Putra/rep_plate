import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'barcode_screen.dart';
import 'food_log_screen.dart';
import 'scan_label_screen.dart';
import 'meal_prompt_screen.dart';
import 'saved_meals_screen.dart';
import 'ui.dart';

/// Add food: search the user's Foods, shortcuts, and the recent ones with a quick add.
/// Logs on [day] (default today) into the Meal Slot [slot] (default from the time of day).
class FoodPickerScreen extends StatefulWidget {
  const FoodPickerScreen({super.key, required this.app, this.day, this.slot, this.now});

  final AppLayer app;
  final DateTime? day;
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;

  @override
  State<FoodPickerScreen> createState() => _FoodPickerScreenState();
}

class _FoodPickerScreenState extends State<FoodPickerScreen> {
  final _search = TextEditingController();
  late final DateTime _now = widget.now ?? DateTime.now();
  late Future<(List<(Food, FoodLogEntry?)>, List<Food>)> _data = _load();
  List<MealSlot> _slots = [];
  late int? _slot = widget.slot;

  AppLayer get app => widget.app;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    app.addListener(_reload);
    app.foodLog.mealSlots().then((s) {
      if (mounted) setState(() => (_slots = s, _slot ??= defaultSlotFor(_now, s)));
    });
  }

  @override
  void dispose() {
    app.removeListener(_reload);
    _search.dispose();
    super.dispose();
  }

  void _reload() => setState(() {
        _data = _load();
      });

  Future<(List<(Food, FoodLogEntry?)>, List<Food>)> _load() async {
    final recent = await app.foodLog.recentFoods(limit: 6);
    return ([for (final f in recent) (f, await app.foodLog.lastEntryOf(f.id))], await app.nutrition.foods());
  }

  DateTime get _at {
    final d = widget.day ?? _now;
    return DateTime(d.year, d.month, d.day, _now.hour, _now.minute);
  }

  String get _slotName => _slots.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  void _log(Food food) => pushScreen<void>(
      context, EntryScreen(app: app, foodName: food.name, food: food, day: widget.day, slot: _slot, now: widget.now));

  Future<void> _pickSlot() async {
    final id = await pickOne<int>(context, 'Meal Slot', [for (final s in _slots) (s.id, s.name)]);
    if (id != null) setState(() => _slot = id);
  }

  /// Logs the amount of the last entry of [food] into the chosen Meal Slot.
  Future<void> _quickAdd(Food food, FoodLogEntry last) async {
    final serving = last.serving;
    final match = serving == null ? null : (await app.nutrition.servings(food)).where((s) => s.name == serving.name).firstOrNull;
    if (match != null) {
      await app.foodLog.logServing(food, match, count: serving!.count, at: _at, slot: _slot!);
    } else {
      await app.foodLog.log(food, grams: last.grams, at: _at, slot: _slot!);
    }
    if (mounted) showToast(context, 'Added ${food.name} to $_slotName');
  }

  Future<void> _newFood() async {
    final food = await pushScreen<Food>(context, FoodFormScreen(app: app));
    if (food != null && mounted) _log(food);
  }

  Future<void> _scanLabel() async {
    final food = await pushScreen<Food>(context, ScanLabelScreen(app: app));
    if (food != null && mounted) _log(food);
  }

  Future<void> _scanBarcode() async {
    final food = await pushScreen<Food>(context, BarcodeScreen(app: app));
    if (food != null && mounted) _log(food);
  }

  Widget _shortcut(String label, IconData icon, VoidCallback onTap, {bool blue = false}) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.stat)),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: blue ? AppColors.primaryTint : AppColors.divider, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 20, color: blue ? AppColors.primary : AppColors.ink),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: AppText.cardTitle)),
          ]),
        ),
      );

  Widget _row(Food f, String subtitle, VoidCallback onAdd, {required bool last}) => Container(
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.segmentTrack))),
        child: Row(children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _log(f),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name, style: AppText.body),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.bodySmall),
              ]),
            ),
          ),
          Semantics(
            button: true,
            label: 'Quick add ${f.name} to $_slotName',
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                child: const Icon(LucideIcons.plus, size: 20, color: AppColors.primary),
              ),
            ),
          ),
        ]),
      );

  String _per100(Food f) {
    final k = f.per100g[Nutrient.energyKcal];
    return k == null ? 'N/A per 100 g' : '${formatAmount(k)} kcal per 100 g';
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Add food',
        actions: [
          AppIconButton(icon: LucideIcons.scanText, tooltip: 'Add from label photo', onPressed: _scanLabel),
          Semantics(
            button: true,
            label: 'Meal Slot: $_slotName. Change',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _slots.isEmpty ? null : _pickSlot,
              child: Container(
                height: 36,
                margin: const EdgeInsets.only(left: 4, right: 6),
                padding: const EdgeInsets.only(left: 14, right: 10),
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(18)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(_slotName, style: AppText.label.copyWith(fontSize: 14, color: AppColors.ink)),
                  const SizedBox(width: 4),
                  const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.ink),
                ]),
              ),
            ),
          ),
        ],
        body: ListenableBuilder(
          listenable: _search,
          builder: (context, _) => FutureBuilder(
            future: _data,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const AppLoading();
              final (recent, foods) = snapshot.data!;
              final q = _search.text.trim().toLowerCase();
              final lastOf = {for (final (f, e) in recent) f.id: e};
              final shown = q.isEmpty
                  ? [for (final (f, _) in recent) f]
                  : [for (final f in foods) if (f.name.toLowerCase().contains(q)) f];
              final others = q.isEmpty ? [for (final f in foods) if (!lastOf.containsKey(f.id)) f] : <Food>[];
              Widget heading(String t) => Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(t, style: AppText.cardTitle));
              Widget rows(List<Food> list) => Column(children: [
                    for (final (i, f) in list.indexed)
                      if (lastOf[f.id] case final last?)
                        _row(
                            f,
                            '${last.serving == null ? '${formatAmount(last.grams)} g' : '${formatAmount(last.serving!.count)} serving${last.serving!.count == 1 ? '' : 's'}'}'
                            '${f.per100g[Nutrient.energyKcal] == null ? '' : ' · ${formatAmount(f.per100g[Nutrient.energyKcal]! * last.grams / 100)} kcal'}',
                            () => _quickAdd(f, last),
                            last: i == list.length - 1)
                      else
                        _row(f, _per100(f), () => _log(f), last: i == list.length - 1),
                  ]);
              return ListView(padding: const EdgeInsets.all(16), children: [
                ShadInput(
                  controller: _search,
                  placeholder: const Text('Search foods'),
                  leading: const Icon(LucideIcons.search, size: 20, color: AppColors.inkFaint),
                  decoration: ShadDecoration(color: AppColors.card, border: ShadBorder.none),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 64,
                  children: [
                    _shortcut('Scan label', LucideIcons.scanText, _scanLabel, blue: true),
                    _shortcut('Food photo', LucideIcons.camera,
                        () => pushScreen<void>(context, MealPromptScreen(app: app, day: widget.day, slot: _slot, now: widget.now)),
                        blue: true),
                    _shortcut('Saved Meals', LucideIcons.bookmark, () => pushScreen<void>(context, SavedMealsScreen(app: app))),
                    _shortcut('New food', LucideIcons.filePlus, _newFood),
                    _shortcut('Scan barcode', LucideIcons.scanBarcode, _scanBarcode),
                  ],
                ),
                if (foods.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 24), child: Center(child: Text('No Foods yet. Create one.')))
                else if (q.isNotEmpty && shown.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 24), child: Center(child: Text('No Food matches.')))
                else ...[
                  if (shown.isNotEmpty) ...[heading(q.isEmpty ? 'Recent' : 'Results'), rows(shown)],
                  if (others.isNotEmpty) ...[heading('All Foods'), rows(others)],
                ],
              ]);
            },
          ),
        ),
      );
}

/// Creates a Food by hand, or edits [food]. An empty nutrient field is N/A. Pops with the new Food.
class FoodFormScreen extends StatefulWidget {
  const FoodFormScreen({super.key, required this.app, this.food, this.draft});

  final AppLayer app;
  final Food? food;

  /// Unsaved values to start a new Food from (the id is unused).
  final Food? draft;

  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _form = GlobalKey<ShadFormState>();
  late final _name = TextEditingController(text: (widget.food ?? widget.draft)?.name);
  late final _values = {
    for (final n in Nutrient.values)
      n: TextEditingController(text: switch ((widget.food ?? widget.draft)?.per100g[n]) {
        null => '',
        final v => v.toString().replaceAll(RegExp(r'\.0$'), ''),
      }),
  };
  late FoodSource _source = (widget.food ?? widget.draft)?.source ?? FoodSource.label;
  bool _applyToPastEntries = false;

  @override
  void dispose() {
    _name.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final values = {
      for (final MapEntry(key: n, value: c) in _values.entries)
        if (c.text.trim().isNotEmpty) n: parseNumber(c.text)!,
    };
    final old = widget.food;
    if (old != null) {
      await widget.app.foodLog
          .editFood(old.id, _name.text.trim(), _source, values, applyToPastEntries: _applyToPastEntries);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final food = await widget.app.nutrition.addFood(_name.text.trim(), _source, values);
    if (mounted) Navigator.of(context).pop(food);
  }

  bool _optionalOpen = false;

  static const _main = [Nutrient.energyKcal, Nutrient.proteinG, Nutrient.carbohydrateG, Nutrient.fatG];

  Widget _field(Nutrient n, {String? unit, String? label}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: appFormField(
          label ?? '${n.label} (${n.unit})',
          _values[n]!,
          unit: unit,
          placeholder: 'N/A',
          keyboardType: decimalKeyboard,
          validator: (s) {
            if (s.trim().isEmpty) return null;
            final v = parseNumber(s);
            return v == null || v < 0 ? 'Enter a number of 0 or more, or leave empty for N/A' : null;
          },
        ),
      );

  Future<void> _fromLabel() async {
    final food = await pushScreen<Food>(context, ScanLabelScreen(app: widget.app));
    if (food != null && mounted) Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.food != null;
    return AppPage(
      title: editing ? 'Edit Food' : 'New Food',
      close: true,
      footer: AppButton('Save food', onPressed: _save),
      body: ShadForm(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!editing) ...[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _fromLabel,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(AppRadius.input)),
                  child: const Row(children: [
                    Icon(LucideIcons.scanText, size: 22, color: Color(0xFF1E3A8A)),
                    SizedBox(width: 12),
                    Expanded(
                        child: Text('Fill in from a label photo',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A)))),
                    Icon(LucideIcons.chevronRight, size: 18, color: Color(0xFF1E3A8A)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
            ],
            appFormField('Name', _name, validator: (s) => s.trim().isEmpty ? 'Enter a name' : null),
            const SizedBox(height: 12),
            _field(Nutrient.energyKcal, unit: 'kcal per 100 g', label: 'Energy'),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _field(Nutrient.proteinG, unit: 'g', label: 'Protein')),
              const SizedBox(width: 8),
              Expanded(child: _field(Nutrient.carbohydrateG, unit: 'g', label: 'Carbs')),
              const SizedBox(width: 8),
              Expanded(child: _field(Nutrient.fatG, unit: 'g', label: 'Fat')),
            ]),
            const Text('Where the numbers came from', style: AppText.label),
            const SizedBox(height: 6),
            AppSegmented<FoodSource>(
              value: _source,
              semanticLabel: 'Where the numbers came from',
              options: const [(FoodSource.label, 'From a label'), (FoodSource.estimate, 'My estimate')],
              onChanged: (s) => setState(() => _source = s),
            ),
            const SizedBox(height: 12),
            AppGroup(children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _optionalOpen = !_optionalOpen),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                  child: Row(children: [
                    const Expanded(child: Text('Optional nutrients', style: AppText.body)),
                    Icon(_optionalOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18, color: AppColors.inkFaint),
                  ]),
                ),
              ),
              // Always built, so a value in a hidden field is still validated and saved.
              Offstage(
                offstage: !_optionalOpen,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    for (final n in Nutrient.values.where((n) => !_main.contains(n))) _field(n, unit: n.unit, label: n.label),
                  ]),
                ),
              ),
              // A new Food has no past entries, so the switch is shown but off and disabled.
              Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(children: [
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Apply to past entries', style: AppText.body),
                        SizedBox(height: 2),
                        Text('Update calories already logged for this food', style: AppText.bodySmall),
                      ]),
                    ),
                    ShadSwitch(
                        enabled: editing,
                        value: editing && _applyToPastEntries,
                        onChanged: (v) => setState(() => _applyToPastEntries = v)),
                  ]),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
