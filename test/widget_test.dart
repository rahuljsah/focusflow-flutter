import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/app.dart';
import 'package:focusflow/services/storage_service.dart';
import 'package:focusflow/state/focus_controller.dart';

void main() {
  testWidgets('renders FocusFlow shell and navigates across tabs', (
    tester,
  ) async {
    final controller = FocusController(InMemoryFocusStorage());
    await controller.load();

    await tester.pumpWidget(FocusFlowApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('FocusFlow'), findsOneWidget);
    expect(find.text('Start Focus'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Add Task'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Add Habit'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Focus Minutes (Last 7 Days)'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
  });
}
