import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/core/state/app_scope.dart';
import 'package:pettravelpass/core/theme/app_theme.dart';
import 'package:pettravelpass/features/home/presentation/home_screen.dart';
import 'package:pettravelpass/shared/widgets/app_destination.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('home dashboard renders demo data and triggers navigation', (
    WidgetTester tester,
  ) async {
    final controller = (await tester.runAsync(
      () => createTestController(seedDemo: true),
    ))!;
    addTearDown(() => controller.appDatabase.close());

    AppDestination? tapped;
    await tester.pumpWidget(
      AppScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: HomeScreen(
            title: 'Pet Travel Pass',
            onNavigate: (destination) => tapped = destination,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready for your next journey together'), findsOneWidget);
    expect(find.text('Coastal Weekend — Goa'), findsOneWidget);
    expect(find.text('Buddy'), findsOneWidget);

    await tester.tap(find.text('Plan a trip'));
    await tester.pumpAndSettle();
    expect(tapped, AppDestination.trips);
  });

  testWidgets('home dashboard renders empty state cleanly', (
    WidgetTester tester,
  ) async {
    final controller = (await tester.runAsync(createTestController))!;
    addTearDown(() => controller.appDatabase.close());

    await tester.pumpWidget(
      AppScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const HomeScreen(title: 'Pet Travel Pass'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start your travel pass'), findsOneWidget);
    expect(find.text('Load sample data to explore'), findsOneWidget);
  });
}
