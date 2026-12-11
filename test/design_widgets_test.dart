import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('shared design widgets render and segmented control reports taps', (tester) async {
    var sex = 'm';
    await tester.pumpWidget(ShadApp(
      theme: appTheme(),
      home: StatefulBuilder(
        builder: (context, set) => AppPage(
          title: 'Demo',
          footer: AppButton('Save', onPressed: () {}),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            AppSegmented<String>(value: sex, options: const [('m', 'Male'), ('f', 'Female')], onChanged: (v) => set(() => sex = v)),
            const AppField(label: 'Age', unit: 'yrs'),
            AppGroup(children: [AppTile(title: 'Statistics', icon: LucideIcons.chartColumn, onTap: () {}), const AppTile(title: 'x')]),
            const AppStatCard(label: 'Protein', value: '82', unit: 'g', caption: 'of 130 g', fraction: 0.63),
            const AppHeroCard(child: AppStat('1,040', unit: 'kcal', size: 64)),
            AppUnderlineTabs<int>(value: 0, options: const [(0, 'Diary'), (1, 'Stats')], onChanged: (_) {}),
          ]),
        ),
      ),
    ));
    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.text('Female'));
    await tester.pump();
    expect(sex, 'f');
  });
}
