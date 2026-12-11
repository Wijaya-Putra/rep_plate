import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'backup_screen.dart';
import 'ui.dart';

// Warning banner colors from the mockup; not shared tokens.
const _bannerFill = Color(0xFFFEF2F2);
const _bannerLine = Color(0xFFFECACA);
const _bannerInk = Color(0xFF7F1D1D);

const _rows = [
  (DeleteCategory.foodEntries, 'Food entries', 'Everything logged in the Food diary'),
  (DeleteCategory.workouts, 'Workouts', 'Logged workouts and their Sets'),
  (DeleteCategory.weightEntries, 'Weight Entries', 'Everything in Measures'),
  (DeleteCategory.routines, 'Routines', 'Your saved Routines'),
  (DeleteCategory.foodsAndMeals, 'My foods and Saved Meals', 'Foods and Saved Meals you created'),
];

const _dated = {DeleteCategory.foodEntries, DeleteCategory.workouts, DeleteCategory.weightEntries};

String _day(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

/// Choose what to delete and from when, then confirm by typing DELETE.
class DeleteDataScreen extends StatefulWidget {
  const DeleteDataScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<DeleteDataScreen> createState() => _DeleteDataScreenState();
}

class _DeleteDataScreenState extends State<DeleteDataScreen> {
  final _selected = <DeleteCategory>{};
  bool _range = false;
  late DateTime _from = DateTime.now().subtract(const Duration(days: 30));
  late DateTime _to = DateTime.now();
  late final _fromText = TextEditingController(text: _day(_from));
  late final _toText = TextEditingController(text: _day(_to));

  @override
  void dispose() {
    _fromText.dispose();
    _toText.dispose();
    super.dispose();
  }

  Future<void> _pick(bool from) async {
    final d = await pickDate(context,
        title: from ? 'From' : 'To', initial: from ? _from : _to, first: DateTime(2000), last: DateTime(2100));
    if (d == null) return;
    setState(() {
      if (from) {
        _from = d;
        if (_to.isBefore(d)) _to = d;
      } else {
        _to = d;
        if (_from.isAfter(d)) _from = d;
      }
      _fromText.text = _day(_from);
      _toText.text = _day(_to);
    });
  }

  Future<void> _run({required bool all}) async {
    final what = all
        ? 'every food entry, workout, Routine, Weight Entry, your own foods and Saved Meals'
        : [for (final (c, label, _) in _rows) if (_selected.contains(c)) label].join(', ');
    final ranged = !all && _range && _selected.any(_dated.contains);
    final when = ranged ? ' from ${_day(_from)} to ${_day(_to)}' : '';
    final ok = await showDeleteConfirm(
      context,
      title: all ? 'Delete all data?' : 'Delete selected data?',
      body: 'This removes $what$when from this phone. It can\'t be undone.',
      confirm: all ? 'Delete everything' : 'Delete selected',
    );
    if (!ok) return;
    final layer = widget.app.dataDeletion;
    if (all) {
      await layer.deleteAll();
    } else {
      await layer.delete(_selected, range: _range ? (from: _from, to: _to) : null);
    }
    if (!mounted) return;
    setState(_selected.clear);
    showToast(context, 'Data deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Delete data',
      footer: Column(mainAxisSize: MainAxisSize.min, spacing: 8, children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ShadButton.destructive(
            onPressed: _selected.isEmpty ? null : () => _run(all: false),
            child: const Text('Delete selected'),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _run(all: true),
          child: Container(
            height: 44,
            alignment: Alignment.center,
            child: Text('Delete all data…', style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.destructive)),
          ),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _bannerFill,
              border: Border.all(color: _bannerLine),
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
              const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.destructive),
              Expanded(
                child: Text.rich(
                  TextSpan(style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14, color: _bannerInk), children: [
                    const TextSpan(text: 'Deleted data can\'t be recovered. '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        onTap: () => pushScreen<void>(context, BackupScreen(app: widget.app)),
                        child: Text('Export a backup',
                            style: AppText.bodySmall.copyWith(
                                fontSize: 14, height: 20 / 14, color: _bannerInk, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const TextSpan(text: ' first.'),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          const Text('What to delete', style: AppText.label),
          const SizedBox(height: 10),
          AppGroup(children: [
            for (final (c, title, sub) in _rows)
              Semantics(
                checked: _selected.contains(c),
                label: title,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selected.contains(c) ? _selected.remove(c) : _selected.add(c)),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(spacing: 14, children: [
                        _Check(_selected.contains(c)),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(title, style: AppText.body),
                            Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub, style: AppText.bodySmall)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 14),
          const Text('From when', style: AppText.label),
          const SizedBox(height: 10),
          AppSegmented<bool>(
            value: _range,
            onChanged: (v) => setState(() => _range = v),
            options: const [(false, 'All time'), (true, 'Date range')],
          ),
          if (_range) ...[
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
              Expanded(child: _dateField('From', _from, true)),
              Expanded(child: _dateField('To', _to, false)),
            ]),
            const SizedBox(height: 8),
            const Text('Dates apply to Food entries, Workouts and Weight Entries. Routines, foods and Saved Meals have no date, so they are always deleted in full.',
                style: AppText.caption),
          ],
        ],
      ),
    );
  }

  Widget _dateField(String label, DateTime d, bool from) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(from),
        child: AbsorbPointer(child: AppField(label: label, controller: from ? _fromText : _toText, readOnly: true)),
      );
}

class _Check extends StatelessWidget {
  const _Check(this.on);

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: on ? AppColors.primary : AppColors.card,
          border: Border.all(color: on ? AppColors.primary : AppColors.placeholder, width: 2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: on ? const Icon(LucideIcons.check, size: 14, color: AppColors.card) : null,
      );
}

/// The confirm dialog: the user must type DELETE. True when confirmed.
Future<bool> showDeleteConfirm(BuildContext context,
    {required String title, required String body, required String confirm}) async {
  final ok = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: const Color(0x800F172A),
    pageBuilder: (context, _, _) => _ConfirmDialog(title: title, body: body, confirm: confirm),
  );
  return ok == true;
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({required this.title, required this.body, required this.confirm});

  final String title;
  final String body;
  final String confirm;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _text.text.trim() == 'DELETE';
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 210, 20, MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            namesRoute: true,
            label: widget.title,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.hero)),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 14, children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: AppColors.destructiveTint, shape: BoxShape.circle),
                  child: const Icon(LucideIcons.trash2, size: 24, color: AppColors.destructive),
                ),
                Text(widget.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.ink)),
                Text(widget.body, style: AppText.bodySmall.copyWith(fontSize: 15, height: 22 / 15)),
                Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
                  const Text('Type DELETE to confirm', style: AppText.label),
                  ShadInput(
                    controller: _text,
                    placeholder: const Text('DELETE'),
                    autofocus: false,
                    onChanged: (_) => setState(() {}),
                  ),
                ]),
                GestureDetector(
                  onTap: enabled ? () => Navigator.of(context).pop(true) : null,
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: enabled ? AppColors.destructive : AppColors.destructiveDisabled,
                        borderRadius: BorderRadius.circular(AppRadius.button)),
                    child: Text(widget.confirm, style: AppText.button.copyWith(color: AppColors.card)),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(false),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    child: Text('Cancel', style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
