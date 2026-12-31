import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/core/theme/app_theme.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:pettravelpass/features/pets/presentation/pet_form_screen.dart';

void main() {
  testWidgets('validates required pet name and weight range', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const PetFormScreen()),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add pet'));
    await tester.tap(find.widgetWithText(FilledButton, 'Add pet'));
    await tester.pumpAndSettle();
    expect(find.text("Please enter your pet's name."), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pet name *'),
      'Coco',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg)'),
      '999',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add pet'));
    await tester.tap(find.widgetWithText(FilledButton, 'Add pet'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid weight between 0 and 200 kg.'),
      findsOneWidget,
    );
  });

  testWidgets('edit mode pre-populates pet data and saves', (
    WidgetTester tester,
  ) async {
    final now = DateTime(2026, 12, 31);
    final buddy = Pet(
      id: 'p1',
      name: 'Buddy',
      species: 'Dog',
      breed: 'Golden Retriever',
      createdAt: now,
      updatedAt: now,
    );
    Pet? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PetFormScreen(initialPet: buddy, onSaved: (pet) => saved = pet),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit pet'), findsOneWidget);
    expect(find.text('Buddy'), findsOneWidget);

    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(saved?.name, 'Buddy');
  });
}
