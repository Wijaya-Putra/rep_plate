import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/design.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('input text and placeholder sit in the middle of the field', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await t.pumpWidget(ShadApp(
      theme: appTheme(),
      home: Center(child: SizedBox(width: 300, child: ShadInput(controller: c, placeholder: const Text('Name')))),
    ));
    final box = t.getCenter(find.byType(ShadInput)).dy;
    expect(t.getCenter(find.text('Name')).dy, closeTo(box, 1.5));
    expect(t.getCenter(find.byType(EditableText)).dy, closeTo(box, 1.5));
  });
}
