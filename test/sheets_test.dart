import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/sheets.dart';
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
}
