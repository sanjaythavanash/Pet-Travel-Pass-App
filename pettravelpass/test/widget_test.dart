import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/app.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('mobile layout uses NavigationBar and switches destinations', (
    WidgetTester tester,
  ) async {
    final controller = (await tester.runAsync(
      () => createTestController(seedDemo: true),
    ))!;
    addTearDown(() => controller.appDatabase.close());

    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(PetTravelPassApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Pets')));
    await tester.pumpAndSettle();
    expect(find.text('Search by name, breed, or microchip'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Trips')));
    await tester.pumpAndSettle();
    expect(find.text('Coastal Weekend'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Local data management'), findsOneWidget);
  });

  testWidgets('wide layout uses NavigationRail without overflow', (
    WidgetTester tester,
  ) async {
    final controller = (await tester.runAsync(
      () => createTestController(seedDemo: true),
    ))!;
    addTearDown(() => controller.appDatabase.close());

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(PetTravelPassApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
