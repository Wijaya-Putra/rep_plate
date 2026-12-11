import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A page route without Material. Replaces MaterialPageRoute.
Route<T> appRoute<T>(Widget screen) => PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    );

/// Pushes [screen]; completes with the value the screen pops with.
Future<T?> pushScreen<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(appRoute<T>(screen));

/// A page: title bar with back button and [actions], [body], and a floating [fab].
class AppPage extends StatelessWidget {
  const AppPage({super.key, this.title, this.titleWidget, this.actions = const [], required this.body, this.fab})
      : assert((title == null) != (titleWidget == null));

  final String? title;
  final Widget? titleWidget;
  final List<Widget> actions;
  final Widget body;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ColoredBox(
      color: theme.colorScheme.background,
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(children: [
              if (Navigator.of(context).canPop())
                AppIconButton(
                    icon: LucideIcons.arrowLeft, tooltip: 'Back', onPressed: () => Navigator.of(context).maybePop()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: titleWidget ?? Text(title!, style: theme.textTheme.h4, overflow: TextOverflow.ellipsis),
                ),
              ),
              ...actions,
            ]),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
              child: Stack(children: [
                Positioned.fill(child: body),
                if (fab != null) Positioned(right: 16, bottom: 16, child: fab!),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A ghost icon button with an accessibility label.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.tooltip, this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        label: tooltip,
        child: ShadIconButton.ghost(icon: Icon(icon), onPressed: onPressed),
      );
}

/// A centered loading spinner.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: SizedBox(width: 120, child: ShadProgress()));
}

void showToast(BuildContext context, String message) =>
    ShadToaster.of(context).show(ShadToast(description: Text(message)));

/// Asks for confirmation; true when the user taps [confirm].
Future<bool> confirmDialog(BuildContext context,
    {required String title, required String body, required String confirm}) async {
  final ok = await showShadDialog<bool>(
    context: context,
    builder: (context) => ShadDialog.alert(
      title: Text(title),
      description: Text(body),
      actions: [
        ShadButton.outline(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ShadButton(onPressed: () => Navigator.pop(context, true), child: Text(confirm)),
      ],
    ),
  );
  return ok == true;
}

/// A tappable list row.
class AppTile extends StatelessWidget {
  const AppTile({super.key, required this.title, this.subtitle, this.trailing, this.onTap});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ShadItem(
        title: Text(title),
        description: subtitle == null ? null : Text(subtitle!),
        actions: trailing,
        onPressed: onTap,
      );
}

/// 12-hour time such as "7:05 PM".
String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// Date such as "Dec 10, 2026".
String formatDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${m[d.month - 1]} ${d.day}, ${d.year}';
}

/// Picks a date in a dialog; null when dismissed.
Future<DateTime?> pickDate(BuildContext context,
    {required String title, required DateTime initial, required DateTime first, required DateTime last}) {
  return showShadDialog<DateTime>(
    context: context,
    builder: (context) => ShadDialog(
      title: Text(title),
      child: ShadCalendar(
        selected: initial,
        fromMonth: first,
        toMonth: last,
        selectableDayPredicate: (d) => !d.isBefore(first) && !d.isAfter(last),
        onChanged: (d) => Navigator.pop(context, d),
      ),
    ),
  );
}

/// Picks a time of day in a dialog; null when dismissed.
Future<({int hour, int minute})?> pickTime(BuildContext context, DateTime initial) {
  var value = ShadTimeOfDay.fromDateTime(initial);
  return showShadDialog<({int hour, int minute})>(
    context: context,
    builder: (context) => ShadDialog(
      title: const Text('Time'),
      actions: [
        ShadButton.outline(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ShadButton(
            onPressed: () => Navigator.pop(context, (hour: value.hour, minute: value.minute)),
            child: const Text('OK')),
      ],
      child: ShadTimePicker(
        showSeconds: false,
        initialValue: value,
        onChanged: (v) => value = v,
      ),
    ),
  );
}

/// Asks the user to pick one of [options]; null when dismissed.
Future<T?> pickOne<T>(BuildContext context, String title, List<(T, String)> options) => showShadDialog<T>(
      context: context,
      builder: (context) => ShadDialog(
        title: Text(title),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (value, label) in options)
              ShadButton.ghost(onPressed: () => Navigator.pop(context, value), child: Text(label)),
          ]),
        ),
      ),
    );
