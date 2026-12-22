import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design.dart';
import '../format.dart';
import 'sheets.dart';

/// A page route without Material. Replaces MaterialPageRoute.
Route<T> appRoute<T>(Widget screen) => PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    );

/// Pushes [screen]; completes with the value the screen pops with.
Future<T?> pushScreen<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(appRoute<T>(screen));

/// Runs [load] once, and again each time [listenable] notifies. A parent rebuild does not run it again.
class LiveQuery<T> extends StatefulWidget {
  const LiveQuery({super.key, required this.listenable, required this.load, required this.builder});

  final Listenable listenable;
  final Future<T> Function() load;
  final Widget Function(BuildContext context, AsyncSnapshot<T> snapshot) builder;

  @override
  State<LiveQuery<T>> createState() => _LiveQueryState<T>();
}

class _LiveQueryState<T> extends State<LiveQuery<T>> {
  late Future<T> _future = widget.load();

  void _reload() {
    if (!mounted) return;
    setState(() {
      _future = widget.load();
    });
  }

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_reload);
  }

  @override
  void didUpdateWidget(LiveQuery<T> old) {
    super.didUpdateWidget(old);
    if (old.listenable != widget.listenable) {
      old.listenable.removeListener(_reload);
      widget.listenable.addListener(_reload);
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_reload);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(future: _future, builder: widget.builder);
}

/// A page. Tab roots (cannot pop) get the large title on the page background.
/// Pushed screens get the white bar with back button, [title] and [actions].
/// [subtitle] shows above a large title. [footer] pins a bar (for example a Save button) at the bottom.
class AppPage extends StatelessWidget {
  const AppPage(
      {super.key,
      this.title,
      this.titleWidget,
      this.subtitle,
      this.actions = const [],
      required this.body,
      this.fab,
      this.footer,
      this.close = false})
      : assert((title == null) != (titleWidget == null));

  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Widget? fab;
  final Widget? footer;

  /// Shows an X instead of the back arrow (forms that open over the previous screen).
  final bool close;

  @override
  Widget build(BuildContext context) {
    // The route of this page, not Navigator.canPop(): that is also true for a tab below a pushed screen.
    final canPop = ModalRoute.canPopOf(context) ?? false;
    final header = canPop
        ? Container(
            height: 56,
            padding: const EdgeInsets.only(left: 4, right: 6),
            decoration: const BoxDecoration(
                color: AppColors.card, border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Row(children: [
              AppIconButton(
                  icon: close ? LucideIcons.x : LucideIcons.arrowLeft,
                  tooltip: close ? 'Close' : 'Back',
                  onPressed: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 4),
              Expanded(
                child: titleWidget ??
                    Text(title!, style: AppText.barTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              ...actions,
            ]),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 6, 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (subtitle != null)
                    Text(subtitle!, style: AppText.label.copyWith(color: AppColors.inkMuted)),
                  titleWidget ?? Text(title!, style: AppText.pageTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              ...actions,
            ]),
          );
    return ColoredBox(
      color: AppColors.page,
      child: SafeArea(
        child: AboveKeyboard(
          builder: (context, roomy) => Column(children: [
            header,
            Expanded(
              child: Stack(children: [
                Positioned.fill(child: body),
                if (fab != null) Positioned(right: 16, bottom: 16, child: fab!),
              ]),
            ),
            if (footer != null && roomy) AppBottomBar(child: footer!),
          ]),
        ),
      ),
    );
  }
}

/// The part of a page above the keyboard. [builder] gets false when an open keyboard leaves so little height
/// (a phone in landscape) that a pinned bar must go until the keyboard closes.
class AboveKeyboard extends StatelessWidget {
  const AboveKeyboard({super.key, required this.builder});

  final Widget Function(BuildContext context, bool roomy) builder;

  /// A header, a bar and a few lines of content.
  static const _roomy = 260.0;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: builder(context, keyboard == 0 || box.maxHeight - keyboard >= _roomy),
      ),
    );
  }
}

/// White bar pinned at the bottom of a page, with a top rule.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
            color: AppColors.card, border: Border(top: BorderSide(color: AppColors.border))),
        child: child,
      );
}

/// A ghost icon button with an accessibility label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.tooltip, this.onPressed, this.color});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: tooltip,
        child: ShadIconButton.ghost(
            width: 44,
            height: 44,
            icon: Icon(icon, size: 22, color: color ?? AppColors.ink),
            enabled: onPressed != null,
            onPressed: onPressed),
      );
}

/// A centered loading spinner.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: SizedBox(width: 120, child: ShadProgress()));
}

void showToast(BuildContext context, String message) =>
    showBottomToast(ShadToaster.of(context), ShadToast(description: Text(message)));

/// Shows [toast] at the bottom, above the keyboard, and [above] higher when the page has a bar there.
void showBottomToast(ShadToasterState toaster, ShadToast toast, {double above = 0}) =>
    toaster.show(_AboveKeyboardToast(toast, above));

/// The toaster ignores the keyboard. This toast keeps itself above it, also when it opens or closes later.
class _AboveKeyboardToast extends ShadToast {
  _AboveKeyboardToast(this.toast, this.above) : super(alignment: toast.alignment, duration: toast.duration);

  final ShadToast toast;
  final double above;

  @override
  State<ShadToast> createState() => _AboveKeyboardToastState();
}

class _AboveKeyboardToastState extends State<ShadToast> {
  @override
  Widget build(BuildContext context) {
    final _AboveKeyboardToast(:toast, :above) = widget as _AboveKeyboardToast;
    return Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom + above), child: toast);
  }
}

/// Asks for confirmation; true when the user taps [confirm].
Future<bool> confirmDialog(BuildContext context,
        {required String title, required String body, required String confirm, bool destructive = false}) =>
    showConfirmSheet(context,
        icon: destructive ? LucideIcons.trash2 : LucideIcons.circleHelp,
        title: title,
        subtitle: body,
        confirmLabel: confirm,
        destructive: destructive);

/// A list row, 48 high (56 with [subtitle]). Put rows in an [AppGroup].
/// A row with [onTap] and no [trailing] shows a chevron. [icon] shows an icon chip.
class AppTile extends StatelessWidget {
  const AppTile(
      {super.key, required this.title, this.subtitle, this.trailing, this.onTap, this.icon, this.destructive = false});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final end = trailing ??
        (onTap == null ? null : const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.inkFaint));
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: subtitle == null ? 48 : 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
        child: Row(children: [
          if (icon != null) ...[AppIconChip(icon!, destructive: destructive), const SizedBox(width: 12)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.body.copyWith(color: destructive ? AppColors.destructive : AppColors.ink)),
              if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(subtitle!, style: AppText.bodySmall)),
            ]),
          ),
          if (end != null) ...[const SizedBox(width: 8), end],
        ]),
      ),
    );
    if (onTap == null) return row;
    return Semantics(button: true, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row));
  }
}

/// 32 px rounded icon chip used on list rows.
class AppIconChip extends StatelessWidget {
  const AppIconChip(this.icon, {super.key, this.destructive = false, this.dark = false, this.size = 32});

  final IconData icon;
  final bool destructive;
  final bool dark; // 36 px ink chip with a white icon, as on the Home "Last workout" row
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: dark ? AppColors.ink : (destructive ? AppColors.destructiveTint : AppColors.primaryTint),
          borderRadius: BorderRadius.circular(dark ? 10 : AppRadius.chip),
        ),
        child: Icon(icon,
            size: size / 2 + 2,
            color: dark ? AppColors.white : (destructive ? AppColors.destructive : AppColors.primary)),
      );
}

/// White rounded group. Children are separated by a 1 px divider.
class AppGroup extends StatelessWidget {
  const AppGroup({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        padding: padding,
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Column(children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const ColoredBox(color: AppColors.divider, child: SizedBox(height: 1, width: double.infinity)),
            c,
          ],
        ]),
      );
}

/// Round corners for the first and the last row of a list that is built row by row, so it looks like an [AppGroup].
/// A clip, because a border with two colors cannot be painted with a radius.
class AppListRow extends StatelessWidget {
  const AppListRow({super.key, required this.first, required this.last, required this.child});

  final bool first;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(first ? AppRadius.card : 0),
          bottom: Radius.circular(last ? AppRadius.card : 0),
        ),
        child: child,
      );
}

/// White rounded card with padding. For a group of rows use [AppGroup].
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.card)),
        child: child,
      );
}

/// Blue hero card (Home "Calories left", Profile "Your Goal"). Text inside is white.
class AppHeroCard extends StatelessWidget {
  const AppHeroCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.hero)),
      child: DefaultTextStyle.merge(style: const TextStyle(color: AppColors.white), child: child),
    );
    return onTap == null ? card : GestureDetector(onTap: onTap, child: card);
  }
}

/// Small grey section heading above a group.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 4, bottom: 4), child: Text(text, style: AppText.label));
}

/// Horizontal progress bar. [fraction] is clamped to 0..1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar(this.fraction,
      {super.key, this.color = AppColors.primary, this.track = AppColors.page, this.height = 6});

  final double fraction;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height,
          color: track,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(widthFactor: fraction.clamp(0, 1).toDouble(), child: ColoredBox(color: color, child: SizedBox(height: height))),
        ),
      );
}

/// Macro / stat card: small [label], big [value] with [unit], optional [caption] and bar.
class AppStatCard extends StatelessWidget {
  const AppStatCard(
      {super.key, required this.label, required this.value, this.unit, this.caption, this.note, this.fraction, this.color = AppColors.primary});

  final String label;
  final String value;
  final String? unit;
  final String? caption;

  /// A small line below the caption. Empty text keeps its height, so cards next to each other line up.
  final String? note;
  final double? fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.stat)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.label.copyWith(fontSize: 12)),
          const SizedBox(height: 4),
          AppStat(value, unit: unit, size: 30),
          if (caption != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(caption!, style: AppText.caption)),
          if (note != null) Text(note!, style: AppText.caption, maxLines: 1),
          if (fraction != null) Padding(padding: const EdgeInsets.only(top: 8), child: AppProgressBar(fraction!, color: color)),
        ]),
      );
}

/// Big bold number with a smaller [unit] (design: Barlow Condensed numbers).
class AppStat extends StatelessWidget {
  const AppStat(this.value, {super.key, this.unit, this.size = 26, this.color});

  final String value;
  final String? unit;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          style: AppText.stat.copyWith(fontSize: size, height: 1.05, color: color ?? AppColors.ink),
          children: [
            TextSpan(text: value),
            if (unit != null)
              TextSpan(
                  text: ' $unit',
                  style: TextStyle(fontSize: size * 0.55, fontWeight: FontWeight.w600, color: color ?? AppColors.inkMuted)),
          ],
        ),
      );
}

/// [AppStat] with free sizes and unit color. The [unit] includes its own space.
Widget bigNumber(String value, String unit,
        {required double size, required double unitSize, Color color = AppColors.ink, Color? unitColor}) =>
    Text.rich(
      TextSpan(
        style: AppText.stat.copyWith(fontSize: size, height: 1.0, color: color),
        children: [
          TextSpan(text: value),
          if (unit.isNotEmpty)
            TextSpan(
                text: unit,
                style: TextStyle(fontSize: unitSize, fontWeight: FontWeight.w600, color: unitColor ?? color)),
        ],
      ),
    );

/// Button kinds from the design: primary (blue), dark (ink), outline, destructive (red), text (no fill),
/// destructiveText (red, no fill), tint (light blue).
enum AppButtonKind { primary, dark, outline, destructive, text, destructiveText, tint }

/// Full-width 52 px button by default. [small] makes it 44 px high (inline). Without [onPressed] it is dimmed.
class AppButton extends StatelessWidget {
  const AppButton(this.label,
      {super.key, this.onPressed, this.kind = AppButtonKind.primary, this.icon, this.small = false, this.expand = true});

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool small;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final leading = icon == null ? null : Icon(icon, size: 20);
    final text = fitLabel(Text(label));
    final height = small ? 44.0 : null;
    final on = onPressed != null; // ShadButton does not dim for a missing onPressed
    final w = switch (kind) {
      AppButtonKind.primary =>
        ShadButton(enabled: on, onPressed: onPressed, leading: leading, height: height, child: text),
      AppButtonKind.dark =>
        ShadButton.secondary(enabled: on, onPressed: onPressed, leading: leading, height: height, child: text),
      AppButtonKind.outline =>
        ShadButton.outline(enabled: on, onPressed: onPressed, leading: leading, height: height, child: text),
      AppButtonKind.destructive =>
        ShadButton.destructive(enabled: on, onPressed: onPressed, leading: leading, height: height, child: text),
      AppButtonKind.tint => ShadButton(
          enabled: on,
          onPressed: onPressed,
          leading: leading,
          height: height,
          backgroundColor: AppColors.primaryTint,
          hoverBackgroundColor: AppColors.primaryBarSoft,
          foregroundColor: AppColors.primaryDark,
          child: text),
      AppButtonKind.text => ShadButton.ghost(enabled: on, onPressed: onPressed, leading: leading, child: text),
      AppButtonKind.destructiveText => ShadButton.ghost(
          enabled: on,
          onPressed: onPressed,
          leading: leading,
          foregroundColor: AppColors.destructive,
          hoverForegroundColor: AppColors.destructive,
          hoverBackgroundColor: AppColors.destructiveTint,
          child: text),
    };
    return expand ? SizedBox(width: double.infinity, child: w) : w;
  }
}

/// A button label that shrinks instead of overflowing on a narrow screen or with large text.
Widget fitLabel(Widget label) => Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: label));

/// Segmented control (design "Sex" / "Goal" toggles). Equal-width 44 px options.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({super.key, required this.value, required this.options, required this.onChanged, this.semanticLabel});

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semanticLabel,
        container: true,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: AppColors.segmentTrack, borderRadius: BorderRadius.circular(AppRadius.input)),
          child: Row(children: [
            for (final (v, label) in options)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: v == value,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(v),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: v == value
                          ? BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(9),
                              boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 2, offset: Offset(0, 1))])
                          : null,
                      child: Text(label,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: v == value ? AppColors.ink : AppColors.inkMuted)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
}

/// Underline tabs under the header (Food: Diary / Stats). 44 px high, blue underline on the active tab.
class AppUnderlineTabs<T> extends StatelessWidget {
  const AppUnderlineTabs({super.key, required this.value, required this.options, required this.onChanged});

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity, // a Column would centre narrow tabs
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
          for (final (v, label) in options)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: Container(
                height: 44,
                margin: const EdgeInsets.only(right: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(width: 2, color: v == value ? AppColors.primary : AppColors.transparent))),
                child: Text(label,
                    style: AppText.cardTitle.copyWith(color: v == value ? AppColors.ink : AppColors.inkMuted)),
              ),
            ),
        ]),
        ),
      );
}

/// The keyboard for a time as m:ss: the date and time keyboard of Android has a colon. Use it with [MmssFormatter].
const mmssKeyboard = TextInputType.datetime;

/// Input of a time as m:ss: digits and one colon.
/// The keyboard has one key for "/" and ":", and a tap types "/", so every separator becomes the colon.
class MmssFormatter extends TextInputFormatter {
  const MmssFormatter();

  static final _separator = RegExp(r'[:/., -]');
  static final _digit = RegExp(r'[0-9]');

  static String _clean(String text) {
    final out = StringBuffer();
    var colon = false;
    for (final c in text.split('')) {
      if (_digit.hasMatch(c)) out.write(c);
      if (!colon && _separator.hasMatch(c)) {
        out.write(':');
        colon = true;
      }
    }
    return out.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = _clean(newValue.text);
    if (text == newValue.text) return newValue;
    // The text before the cursor stays before it.
    int move(int offset) => offset < 0 ? offset : _clean(newValue.text.substring(0, offset)).length;
    final s = newValue.selection;
    return TextEditingValue(
        text: text, selection: s.copyWith(baseOffset: move(s.baseOffset), extentOffset: move(s.extentOffset)));
  }
}

/// Text input with a 13 px label above, 48 px white box, 12 px radius and an optional [unit] at the end.
class AppField extends StatelessWidget {
  const AppField(
      {super.key,
      required this.label,
      this.controller,
      this.placeholder,
      this.unit,
      this.keyboardType,
      this.inputFormatters,
      this.onChanged,
      this.error,
      this.readOnly = false});

  /// A message in red under the input.
  final String? error;
  final String label;
  final TextEditingController? controller;
  final String? placeholder;
  final String? unit;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        ShadInput(
          controller: controller,
          placeholder: placeholder == null ? null : Text(placeholder!),
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          readOnly: readOnly,
          trailing: unit == null ? null : Text(unit!, style: AppText.body.copyWith(fontSize: 14, color: AppColors.inkMuted, fontWeight: FontWeight.w400)),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
                liveRegion: true, child: Text(error!, style: AppText.bodySmall.copyWith(color: AppColors.destructive))),
          ),
      ]);
}

/// Space left and right of the content of a sheet.
const sheetPadding = 16.0;

/// Bottom sheet: scrim, white panel with 24 px top radius and a grab handle (Workout complete dialog).
Future<T?> showAppSheet<T>(BuildContext context, Widget Function(BuildContext) builder) => showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: AppColors.scrim,
      pageBuilder: (context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          // A long sheet stops below the status bar, so there is always scrim to tap.
          padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 24, bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 10, bottom: 20),
            decoration: const BoxDecoration(
                color: AppColors.card, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            child: SafeArea(
              top: false,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(
                    child: Container(
                        key: const ValueKey('sheet-handle'),
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(color: AppColors.handle, borderRadius: BorderRadius.circular(3)))),
                // The padding is inside the scroll view, so that the fill of a selected row can reach the edges.
                // The sheet is below the status bar. A grid, such as the one of ShadCalendar, would leave room for it.
                Flexible(
                    child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: sheetPadding),
                            child: Builder(builder: builder)))),
              ]),
            ),
          ),
        ),
      ),
    );

/// The user's first day of the week (DateTime.monday..sunday). It comes with the theme, so it is there on the first frame.
int weekStartDay(BuildContext context) => ShadTheme.of(context).calendarTheme.weekStartsOn ?? DateTime.monday;

/// Picks a date in a sheet; null when dismissed.
Future<DateTime?> pickDate(BuildContext context,
    {required String title, required DateTime initial, required DateTime first, required DateTime last}) {
  return showAppSheet<DateTime>(
    context,
    (context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: AppText.sectionTitle),
      const SizedBox(height: 12),
      Center(
        child: ShadCalendar(
          selected: initial,
          fromMonth: first,
          toMonth: last,
          selectableDayPredicate: (d) => !d.isBefore(first) && !d.isAfter(last),
          onChanged: (d) => Navigator.pop(context, d),
        ),
      ),
    ]),
  );
}

/// Picks a time of day in a sheet; null when dismissed.
Future<({int hour, int minute})?> pickTime(BuildContext context, DateTime initial) {
  var value = ShadTimeOfDay.fromDateTime(initial);
  return showAppSheet<({int hour, int minute})>(
    context,
    (context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Time', style: AppText.sectionTitle),
      const SizedBox(height: 12),
      Center(child: ShadTimePicker(showSeconds: false, initialValue: value, onChanged: (v) => value = v)),
      const SizedBox(height: 14),
      AppButton('OK', onPressed: () => Navigator.pop(context, (hour: value.hour, minute: value.minute))),
      const SizedBox(height: 8),
      AppButton('Cancel', kind: AppButtonKind.text, onPressed: () => Navigator.pop(context)),
    ]),
  );
}

/// Asks the user to pick one of [options]; null when dismissed. [selected] is the current value, null for actions.
/// [destructive] is the option that removes something; it is red.
Future<T?> pickOne<T>(BuildContext context, String title, List<(T, String)> options,
        {T? selected, T? destructive}) =>
    showOptionSheet<T>(context, title: title, options: options, selected: selected, destructive: destructive);

/// Asks for a day of the week (DateTime.monday..sunday); null when dismissed.
Future<int?> pickWeekday(BuildContext context, String title, int current) =>
    pickOne<int>(context, title, [for (final (i, d) in weekdayNames.indexed) (i + 1, d)], selected: current);

/// 1.5 px dashed line across its width.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, this.color = AppColors.placeholder});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(height: 2, child: CustomPaint(painter: _DashPainter(color)));
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 1), Offset(x + 4, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
