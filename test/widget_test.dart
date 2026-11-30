import 'package:canopy_pm/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CanopyApp boots into multi-project portfolio and navigates',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    tester.view.physicalSize = const Size(1280, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const CanopyApp());
    await tester.pumpAndSettle();

    // Portfolio screen renders with sample projects
    expect(find.text('My Workspace'), findsOneWidget);
    expect(find.text('Verdant Mobile v2'), findsAtLeastNWidgets(1));
    expect(find.text('Q4 Brand & Web Refresh'), findsAtLeastNWidgets(1));

    // Open Customize & Theme screen
    await tester.tap(find.text('Customize & Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Preferences'), findsOneWidget);
    expect(find.text('Forest Canopy'), findsOneWidget);
    expect(find.text('Custom Color Mixer'), findsOneWidget);

    // Open My Focus screen
    await tester.tap(find.text('My Focus'));
    await tester.pumpAndSettle();
    expect(find.text('Cross-project clarity on what matters most right now.'),
        findsOneWidget);
  });
}
