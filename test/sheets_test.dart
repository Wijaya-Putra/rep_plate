import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/sheets.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Future<void> _open(WidgetTester tester, void Function(BuildContext) open) async {
  await tester.pumpWidget(ShadApp(
    theme: appTheme(),
    home: Builder(builder: (context) => ShadButton(onPressed: () => open(context), child: const Text('Open'))),
  ));
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('option sheet shows title, subtitle, 58 px rows and a check; a tap returns the value', (tester) async {
    String? result;
    await _open(tester, (c) async {
      result = await showOptionSheet<String>(c,
          title: 'Set type', subtitle: 'Pick one', options: const [('n', 'Normal'), ('w', 'Warm-up')], selected: 'w');
    });
    expect(find.text('Set type'), findsOneWidget);
    expect(find.text('Pick one'), findsOneWidget);
    expect(find.byKey(const ValueKey('sheet-handle')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('sheet-option-n'))).height, 58);
    expect(find.byKey(const ValueKey('sheet-check-w')), findsOneWidget);
    expect(find.byKey(const ValueKey('sheet-check-n')), findsNothing);
    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();
    expect(result, 'n');
  });

  testWidgets('the selected row has the check and the light blue fill, and screen readers hear it', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, (c) => showOptionSheet<String>(c,
        title: 'Set type', options: const [('n', 'Normal'), ('w', 'Warm-up'), ('remove', 'Remove Set')], selected: 'w', destructive: 'remove'));
    Finder fill(String v) => find.descendant(
        of: find.byKey(ValueKey('sheet-option-$v')),
        matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.selectedTint));
    expect(fill('w'), findsOneWidget);
    expect(fill('n'), findsNothing);
    expect(tester.getSize(fill('w')), Size(tester.view.physicalSize.width / tester.view.devicePixelRatio, 58));
    expect(tester.getSemantics(find.text('Warm-up')), isSemantics(isButton: true, hasSelectedState: true, isSelected: true));
    expect(tester.getSemantics(find.text('Normal')), isSemantics(isButton: true, hasSelectedState: true, isSelected: false));
    expect(tester.getSemantics(find.text('Remove Set')), isSemantics(isButton: true, hasSelectedState: false));
    semantics.dispose();
  });

  testWidgets('only the caller makes a row destructive: a name that starts with "Remove" is a normal choice', (tester) async {
    await _open(tester, (c) => pickOne<int>(c, 'Meal Slot', const [(1, 'Remove later'), (2, 'Lunch'), (3, 'Clear')],
        selected: 1, destructive: 3));
    Color? color(String label) => tester.widget<Text>(find.text(label)).style!.color;
    expect(find.byKey(const ValueKey('sheet-check-1')), findsOneWidget);
    expect([for (final l in ['Remove later', 'Lunch', 'Clear']) color(l)],
        [AppColors.ink, AppColors.ink, AppColors.destructive]);
  });

  testWidgets('a sheet of actions shows no selection', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, (c) => pickOne<String>(c, 'Bench Press', const [('up', 'Move up'), ('remove', 'Remove Exercise')]));
    expect(find.byIcon(LucideIcons.check), findsNothing);
    expect(tester.getSemantics(find.text('Move up')), isSemantics(isButton: true, hasSelectedState: false));
    semantics.dispose();
  });

  testWidgets('confirm sheet has title, primary button and Cancel; both return a bool', (tester) async {
    bool? result;
    await _open(tester, (c) async {
      result = await showConfirmSheet(c,
          icon: LucideIcons.trash, title: 'Delete it?', subtitle: 'No undo.', confirmLabel: 'Delete', destructive: true);
    });
    expect(find.text('Delete it?'), findsOneWidget);
    expect(find.byKey(const ValueKey('sheet-handle')), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(tester.getSize(find.text('Cancel').first).height, greaterThan(0));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(result, true);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, false);
  });

  testWidgets('input sheet shares the frame; Save returns the text, Cancel returns null', (tester) async {
    String? result = 'unset';
    await _open(tester, (c) async => result = await showInputSheet(c, title: 'Rename', initial: 'Lunch'));
    expect(find.byKey(const ValueKey('sheet-handle')), findsOneWidget);
    await tester.enterText(find.byType(EditableText), ' Brunch ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result, 'Brunch');

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('the old dialog helpers open the shared sheet', (tester) async {
    await _open(tester, (c) => pickOne<int>(c, 'Pick', [(1, 'One')]));
    expect(find.byKey(const ValueKey('sheet-handle')), findsOneWidget);
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
  });

  testWidgets('confirmDialog uses the shared sheet', (tester) async {
    await _open(tester, (c) => confirmDialog(c, title: 'Sure?', body: 'Body', confirm: 'Yes'));
    expect(find.byKey(const ValueKey('sheet-handle')), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
  });
}
