import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/app.dart';

void main() {
  testWidgets('mobile layout uses NavigationBar and switches destinations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PetTravelPassApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Pets')));
    await tester.pumpAndSettle();
    expect(find.text('Milo'), findsOneWidget);
    expect(
      find.text('Sample pet profiles (local database added in Phase 3)'),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: navBar, matching: find.text('Trips')));
    await tester.pumpAndSettle();
    expect(
      find.text('Plan upcoming trips and track travel preparation checklists.'),
      findsOneWidget,
    );
  });

  testWidgets('wide layout uses NavigationRail without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PetTravelPassApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
