import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'barcode_screen.dart';
import 'food_log_screen.dart';
import 'scan_label_screen.dart';
import 'serving_form_screen.dart';
import 'meal_prompt_screen.dart';
import 'meal_slot_sheet.dart';
import 'quick_add_screen.dart';
import 'saved_meals_screen.dart';
import 'ui.dart';

/// The short name of [source], such as "TKPI".
String sourceName(FoodSource source) => switch (source) {
      FoodSource.label => 'Label',
      FoodSource.estimate => 'Estimate',
      FoodSource.mealPhoto => 'Meal photo',
      FoodSource.tkpi => 'TKPI',
      FoodSource.barcode => 'Barcode',
      FoodSource.quickAdd => 'Quick add', // Only an entry has this source.
    };

/// Add food: search the user's Foods, shortcuts, the recent ones, then the other saved ones. Each Food has a
/// one-tap add with Undo.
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
  late Future<List<FoodPick>> _data = _load();
  List<MealSlot> _slots = [];
  late int? _slot = widget.slot;

  /// True while [_slot] comes from the time of day.
  late bool _slotFromTime = widget.slot == null;

  /// Food ids under "Recent". The order stays after an add, so no row moves under the finger.
  List<int> _recent = [];

  /// Entries added from this screen and not undone.
  /// [foodId] is null for a Quick Add.
  final _added = <({int id, int? foodId, int slot})>[];
  bool _adding = false;

  AppLayer get app => widget.app;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    app.addListener(_reload);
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

  Future<List<FoodPick>> _load() async {
    final slots = await app.foodLog.mealSlots();
    final picks = await app.foodLog.foodPicks();
    final newest = picks.where((p) => p.lastUsed != null).toList()..sort((a, b) => b.lastUsed!.compareTo(a.lastUsed!));
    if (mounted) {
      setState(() {
        _slots = slots;
        if (!slots.any((s) => s.id == _slot)) {
          _slot = defaultSlotFor(_now, slots);
          _slotFromTime = true;
        }
        _recent = [
          for (final p in newest.take(6))
            if (!_recent.contains(p.food.id)) p.food.id,
          ..._recent,
        ];
      });
    }
    return picks;
  }

  DateTime get _at {
    final d = widget.day ?? _now;
    return DateTime(d.year, d.month, d.day, _now.hour, _now.minute);
  }

  String _nameOf(int? slot) => _slots.where((s) => s.id == slot).firstOrNull?.name ?? '';
  String get _slotName => _nameOf(_slot);

  Future<void> _log(Food food) async {
    final added = await pushScreen<AddedEntry>(
        context, EntryScreen(app: app, foodName: food.name, food: food, day: widget.day, slot: _slot, now: widget.now));
    if (added != null && mounted) _wasAdded(food.name, food.id, added);
  }

  Future<void> _pickSlot() async {
    ShadToaster.of(context).hide(); // It would cover the popup. The green check still undoes an add.
    final id = await pickMealSlot(context, app, day: _at, selected: _slot!, pickedAt: _slotFromTime ? _now : null);
    if (id != null && mounted) setState(() => (_slot = id, _slotFromTime = false));
  }

  Future<void> _quickAdd(FoodPick pick) async {
    if (_adding || _slot == null) return;
    _adding = true;
    final slot = _slot!;
    try {
      final id = await app.foodLog.logPick(pick, at: _at, slot: slot);
      if (mounted) _wasAdded(pick.food.name, pick.food.id, (id: id, slot: slot));
    } finally {
      _adding = false;
    }
  }

  void _wasAdded(String name, int? foodId, AddedEntry entry) => _wereAdded(name, entry.slot, [(entry.id, foodId)]);

  /// One Undo takes back all of [entries]: (entry id, Food id) each.
  void _wereAdded(String name, int slot, List<(int, int?)> entries) {
    if (!mounted || entries.isEmpty) return;
    setState(() => _added.addAll([for (final (id, foodId) in entries) (id: id, foodId: foodId, slot: slot)]));
    final toaster = ShadToaster.of(context);
    // Above the Done bar.
    showBottomToast(toaster, above: 76, ShadToast(
      alignment: Alignment.bottomCenter,
      backgroundColor: AppColors.ink,
      border: ShadBorder.none,
      radius: BorderRadius.circular(14),
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      actionPadding: EdgeInsets.zero,
      closeIcon: const SizedBox.shrink(), // The default one is invisible and covers Undo.
      description: Row(children: [
        const Icon(LucideIcons.check, size: 20, color: AppColors.successBright),
        const SizedBox(width: 10),
        Expanded(
          child: Text('$name added to ${_nameOf(slot)}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: AppColors.white)),
        ),
      ]),
      action: ShadButton.ghost(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: AppColors.primarySoft,
        hoverForegroundColor: AppColors.primarySoft,
        hoverBackgroundColor: AppColors.transparent,
        onPressed: () => _undo([for (final (id, _) in entries) id], toaster),
        child: const Text('Undo'),
      ),
    ));
  }

  /// The message can outlive this screen, so this also works after Done.
  Future<void> _undo(List<int> ids, ShadToasterState toaster) async {
    toaster.hide();
    await app.foodLog.undoAdd(ids);
    if (mounted) setState(() => _added.removeWhere((a) => ids.contains(a.id)));
  }

  Future<void> _newFood() async {
    final food = await pushScreen<Food>(context, FoodFormScreen(app: app));
    if (food != null && mounted) await _log(food);
  }

  Future<void> _scanLabel() async {
    final food = await pushScreen<Food>(context, ScanLabelScreen(app: app));
    if (food != null && mounted) await _log(food);
  }

  Future<void> _scanBarcode() async {
    final food = await pushScreen<Food>(context, BarcodeScreen(app: app));
    if (food != null && mounted) await _log(food);
  }

  Future<void> _justCalories() async {
    final added = await pushScreen<(String, AddedEntry)>(
        context, QuickAddScreen(app: app, day: widget.day, slot: _slot, now: widget.now));
    if (added != null && mounted) _wasAdded(added.$1, null, added.$2);
  }

  Future<void> _mealPhoto() async {
    final saved =
        await pushScreen<bool>(context, MealPromptScreen(app: app, day: widget.day, slot: _slot, now: widget.now));
    if (saved == true && mounted) Navigator.of(context).pop(); // Back to the food diary.
  }

  Future<void> _savedMeals() => pushScreen<void>(
      context,
      SavedMealsScreen(
          app: app,
          day: widget.day,
          slot: _slot,
          now: widget.now,
          onLogged: (meal, slot, entries) => _wereAdded(meal.name, slot, entries)));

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

  String _lastUsed(DateTime d) => ' · last used ${dayInSentence(d, _now)}';

  /// [result]: a search result, which also shows the source and the last use.
  Widget _row(FoodPick p, {bool result = false}) {
    final f = p.food;
    final added = _added.where((a) => a.foodId == f.id && a.slot == _slot).lastOrNull;
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: result ? const EdgeInsets.fromLTRB(16, 6, 8, 6) : const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _log(f),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(f.name, style: AppText.body),
                if (result)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(999)),
                    child: Text(sourceName(f.source), style: AppText.caption.copyWith(fontWeight: FontWeight.w600)),
                  ),
              ]),
              const SizedBox(height: 2),
              Text(
                  '${p.amountText} · ${p.kcal == null ? 'N/A' : '${formatAmount(p.kcal!)} kcal'}'
                  '${result && p.lastUsed != null ? _lastUsed(p.lastUsed!) : ''}',
                  style: AppText.bodySmall),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: added == null ? 'Quick add ${f.name} to $_slotName' : '${f.name} added. Undo',
          child: GestureDetector(
            onTap: () => added == null ? _quickAdd(p) : _undo([added.id], ShadToaster.of(context)),
            child: Container(
              width: 44,
              height: 44,
              decoration:
                  BoxDecoration(color: added == null ? AppColors.primaryTint : AppColors.success, shape: BoxShape.circle),
              child: added == null
                  ? const Icon(LucideIcons.plus, size: 20, color: AppColors.primary)
                  : const Icon(LucideIcons.check, size: 20, color: AppColors.white),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _searchField() {
    ShadBorder border(Color color) =>
        ShadBorder.all(width: 2, color: color, radius: BorderRadius.circular(AppRadius.input));
    return Stack(children: [
      ShadInput(
        controller: _search,
        placeholder: const Text('Search foods'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        leading: const Icon(LucideIcons.search, size: 20, color: AppColors.inkFaint),
        trailing: _search.text.isEmpty ? null : const SizedBox(width: 28),
        decoration: ShadDecoration(
          color: AppColors.card,
          border: border(AppColors.card),
          focusedBorder: border(AppColors.primary),
          secondaryFocusedBorder: ShadBorder.none,
        ),
      ),
      if (_search.text.isNotEmpty)
        Positioned(
          right: 2,
          top: 0,
          bottom: 0,
          child: Center(
            child: AppIconButton(
                icon: LucideIcons.x, tooltip: 'Clear search', color: AppColors.inkMuted, onPressed: _search.clear),
          ),
        ),
    ]);
  }

  List<Widget> _results(List<FoodPick> found) {
    Widget button(String label, IconData icon, VoidCallback onTap) => Expanded(
          child: ShadButton(
              height: 48,
              backgroundColor: AppColors.card,
              hoverBackgroundColor: AppColors.divider,
              foregroundColor: AppColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Icon(icon, size: 18, color: AppColors.primaryDark),
              onPressed: onTap,
              child: fitLabel(Text(label))),
        );
    return [
      Text('${found.length} food${found.length == 1 ? '' : 's'}', style: AppText.label),
      const SizedBox(height: 10),
      AppGroup(children: [for (final p in found) _row(p, result: true)]),
      const SizedBox(height: 16),
      const Text("Can't find it?", style: AppText.label),
      const SizedBox(height: 10),
      Row(children: [
        button('Scan label', LucideIcons.scanText, _scanLabel),
        const SizedBox(width: 10),
        button('New food', LucideIcons.plus, _newFood),
      ]),
    ];
  }

  Widget _noResults(String query) => AppCard(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(16)),
            child: const Icon(LucideIcons.search, size: 28, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 12),
          Text('No food called “$query”',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text('Add it once and it shows up in search from then on.',
              style: TextStyle(fontSize: 14, height: 20 / 14, color: AppColors.inkMuted), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton('Scan the label', icon: LucideIcons.scanText, onPressed: _scanLabel),
          const SizedBox(height: 8),
          AppButton('Type it in', kind: AppButtonKind.tint, icon: LucideIcons.pencil, onPressed: _newFood),
          const SizedBox(height: 8),
          AppButton('Estimate from a meal photo', kind: AppButtonKind.outline, onPressed: _mealPhoto),
          ShadButton.link(
              height: 44,
              foregroundColor: AppColors.primaryDark,
              onPressed: _justCalories,
              child: fitLabel(const Text('Just add calories'))),
        ]),
      );

  List<Widget> _start(List<FoodPick> picks) {
    final recent = [for (final id in _recent) ...picks.where((p) => p.food.id == id && p.lastUsed != null)];
    final saved = picks.where((p) => !_recent.contains(p.food.id) || p.lastUsed == null).toList();
    List<Widget> section(String title, List<FoodPick> foods) => [
          if (foods.isNotEmpty) ...[
            Padding(padding: const EdgeInsets.only(top: 20, bottom: 4), child: Text(title, style: AppText.cardTitle)),
            for (final (i, p) in foods.indexed) ...[
              if (i > 0) const ColoredBox(color: AppColors.segmentTrack, child: SizedBox(height: 1)),
              _row(p),
            ],
          ],
        ];
    return [
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 64,
        children: [
          _shortcut('Scan label', LucideIcons.scanText, _scanLabel, blue: true),
          _shortcut('Meal photo', LucideIcons.camera, _mealPhoto, blue: true),
          _shortcut('Saved Meals', LucideIcons.bookmark, _savedMeals),
          _shortcut('New food', LucideIcons.filePlus, _newFood),
        ],
      ),
      ...section('Recent', recent),
      ...section('Saved Foods', saved),
    ];
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Add food',
        actions: [
          AppIconButton(icon: LucideIcons.scanBarcode, tooltip: 'Scan barcode', onPressed: _scanBarcode),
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
        footer: _added.isEmpty
            ? null
            : AppButton('Done · ${_added.length} added', onPressed: () => Navigator.of(context).maybePop()),
        body: FutureBuilder(
          future: _data,
          builder: (context, snapshot) {
            final picks = snapshot.data;
            if (picks == null) return const AppLoading();
            final query = _search.text.trim();
            final found = picks.where((p) => p.food.name.toLowerCase().contains(query.toLowerCase())).toList();
            return ListView(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), children: [
              _searchField(),
              const SizedBox(height: 12),
              if (query.isEmpty) ..._start(picks) else if (found.isEmpty) _noResults(query) else ..._results(found),
            ]);
          },
        ),
      );
}

/// Creates a Food by hand, or edits [food]. An empty nutrient field is N/A. Pops with the new Food.
class FoodFormScreen extends StatefulWidget {
  const FoodFormScreen({super.key, required this.app, this.food, this.draft, this.save = 'Save and log it', this.addingSugar = false});

  /// Opened by an "Add sugar" link: the Sugar field shows below the macros and has the focus. On save, the entries
  /// of [food] of every day that have no sugar value take it.
  final bool addingSugar;

  /// The label of the button that makes a new Food.
  final String save;

  final AppLayer app;
  final Food? food;

  /// Unsaved values to start a new Food from (the id is unused).
  final Food? draft;

  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _form = GlobalKey<ShadFormState>();
  final _fieldKeys = {for (final n in Nutrient.values) n: GlobalKey()};
  late final _name = TextEditingController(text: (widget.food ?? widget.draft)?.name);
  late final _values = {
    for (final n in Nutrient.values)
      n: TextEditingController(text: plainNumber((widget.food ?? widget.draft)?.per100g[n])),
  };
  late final _usual = TextEditingController(text: plainNumber((widget.food ?? widget.draft)?.usualGrams));
  late FoodSource _source = (widget.food ?? widget.draft)?.source ?? FoodSource.label;
  bool _applyToPastEntries = false;
  List<Serving> _servings = [];

  @override
  void initState() {
    super.initState();
    _loadServings();
  }

  Future<void> _loadServings() async {
    final food = widget.food;
    if (food == null) return;
    final s = await widget.app.nutrition.servings(food);
    if (mounted) setState(() => _servings = s);
  }

  /// The calories as typed, for the Serving sizes.
  Nutrients get _typedEnergy => {Nutrient.energyKcal: ?parseNumber(_values[Nutrient.energyKcal]!.text)};

  /// Adds a Serving when [s] is null.
  Future<void> _editServing(Serving? s) async {
    await pushScreen<Serving>(
        context, ServingFormScreen(app: widget.app, food: widget.food!, per100g: _typedEnergy, serving: s));
    await _loadServings();
  }

  Future<void> _delete() async {
    final food = widget.food!;
    final ok = await confirmDialog(context,
        title: 'Delete ${food.name}?',
        body: 'Entries already logged stay. Saved Meals lose this food.',
        confirm: 'Delete',
        destructive: true);
    if (!ok) return;
    await widget.app.foodLog.deleteFood(food.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _name.dispose();
    _usual.dispose();
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// The message for the text of [n], or null when it is good.
  String? _problem(Nutrient n) {
    final text = _values[n]!.text;
    if (text.trim().isEmpty) return null;
    final v = parseNumber(text);
    if (v == null || v < 0) return 'Enter a number of 0 or more, or leave empty for N/A';
    final most = n.maxPer100g;
    // A label value scaled to 100 g can end a hair above the limit.
    return most != null && v > most + 1e-6 ? 'Enter at most ${thousands(most)} ${n.unit} per 100 g' : null;
  }

  /// Brings the first bad nutrient into view: it can be scrolled away or under "Optional nutrients".
  void _showProblem() {
    final bad = [..._main, ...Nutrient.values].where((n) => _problem(n) != null).firstOrNull;
    if (bad == null) return;
    if (!_main.contains(bad)) setState(() => _optionalOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _fieldKeys[bad]!.currentContext;
      if (field != null && field.mounted) {
        Scrollable.ensureVisible(field, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
        Scrollable.ensureVisible(field, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return _showProblem();
    final values = {
      for (final MapEntry(key: n, value: c) in _values.entries)
        if (c.text.trim().isNotEmpty) n: parseNumber(c.text)!,
    };
    final old = widget.food;
    if (old != null) {
      await widget.app.foodLog
          .editFood(old.id, _name.text.trim(), _source, values,
              applyToPastEntries: _applyToPastEntries, usualGrams: parseNumber(_usual.text), fillMissingSugar: widget.addingSugar);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final food = await widget.app.nutrition.addFood(_name.text.trim(), _source, values, usualGrams: parseNumber(_usual.text));
    if (mounted) Navigator.of(context).pop(food);
  }

  bool _optionalOpen = false;

  static const _main = [Nutrient.energyKcal, Nutrient.proteinG, Nutrient.carbohydrateG, Nutrient.fatG];

  Widget _field(Nutrient n, {String? unit, String? label, bool autofocus = false}) => Padding(
        key: _fieldKeys[n],
        padding: const EdgeInsets.only(bottom: 12),
        child: appFormField(
          label ?? '${n.label} (${n.unit})',
          _values[n]!,
          unit: unit,
          placeholder: 'N/A',
          autofocus: autofocus,
          keyboardType: decimalKeyboard,
          validator: (_) => _problem(n),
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
      title: editing ? 'Edit food' : 'New Food',
      close: true,
      footer: AppButton(editing ? 'Save changes' : widget.save, onPressed: _save),
      body: ShadForm(
        key: _form,
        // Not a ListView: that drops the fields out of view, and a dropped field is not validated.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!editing) ...[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _fromLabel,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(AppRadius.input)),
                  child: const Row(children: [
                    Icon(LucideIcons.scanText, size: 22, color: AppColors.primaryInk),
                    SizedBox(width: 12),
                    Expanded(
                        child: Text('Fill in from a label photo',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primaryInk))),
                    Icon(LucideIcons.chevronRight, size: 18, color: AppColors.primaryInk),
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
            if (widget.addingSugar) _field(Nutrient.sugarG, unit: 'g per 100 g', label: 'Sugar', autofocus: true),
            appFormField('Usual portion', _usual,
                unit: 'g',
                placeholder: 'Optional',
                keyboardType: decimalKeyboard,
                validator: (s) {
                  if (s.trim().isEmpty) return null;
                  final v = parseNumber(s);
                  return v == null || v <= 0 || v > 10000 ? 'Enter grams from 0 to ${thousands(10000)}, or leave empty' : null;
                }),
            const SizedBox(height: 12),
            const Text('Where the numbers came from', style: AppText.label),
            const SizedBox(height: 6),
            AppSegmented<FoodSource>(
              value: _source,
              semanticLabel: 'Where the numbers came from',
              options: const [(FoodSource.label, 'From a label'), (FoodSource.estimate, 'My estimate')],
              onChanged: (s) => setState(() => _source = s),
            ),
            const SizedBox(height: 12),
            if (editing) ...[
              const Text('Serving sizes', style: AppText.cardTitle),
              const SizedBox(height: 8),
              AppGroup(children: [
                for (final s in _servings)
                  ListenableBuilder(
                    listenable: _values[Nutrient.energyKcal]!,
                    builder: (context, _) =>
                        AppTile(title: s.name, subtitle: servingLine(s, _typedEnergy), onTap: () => _editServing(s)),
                  ),
                AppTile(title: '+ Add serving', trailing: const SizedBox.shrink(), onTap: () => _editServing(null)),
              ]),
              const SizedBox(height: 12),
            ],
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
                    for (final n in Nutrient.values.where((n) => !_main.contains(n) && !(widget.addingSugar && n == Nutrient.sugarG)))
                      _field(n, unit: n.unit, label: n.label),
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
            // TKPI Foods come with the app; the user did not make them.
            if (editing && widget.food!.source != FoodSource.tkpi) ...[
              const SizedBox(height: 14),
              DeleteRow('Delete food', onTap: _delete),
            ],
          ]),
        ),
      ),
    );
  }
}
