// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrio_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('adds and deletes a meal from the calorie total', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Bugungi holat'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('Ovqat qo‘shish'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Olma');
    await tester.enterText(find.byType(TextField).at(1), '250');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Qo‘shish'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Olma'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);

    final deleteButton = find.byIcon(Icons.delete_outline_rounded);
    await tester.dragUntilVisible(
      deleteButton,
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Olma'), findsNothing);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('Qaytarish'));
    await tester.pumpAndSettle();
    expect(find.text('Olma'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);
  });

  testWidgets('saves profile name and avatar preferences', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Malika');
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();

    expect(find.text('Salom, Malika!'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpApp(tester);
    expect(find.text('Salom, Malika!'), findsOneWidget);
  });

  testWidgets('offers camera and gallery photo entry points', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Kamerani ochish'), findsOneWidget);
    expect(find.text('Galereya'), findsOneWidget);
  });
}

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const NutrioApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}
