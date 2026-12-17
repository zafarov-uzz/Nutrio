// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrio_app/main.dart';

void main() {
  testWidgets('shows daily progress and adds a meal', (tester) async {
    await tester.pumpWidget(const NutrioApp());

    expect(find.text('Bugungi holat'), findsOneWidget);
    expect(find.text('1030'), findsOneWidget);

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
    expect(find.text('1280'), findsOneWidget);
  });
}
