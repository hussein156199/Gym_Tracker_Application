import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_tracker/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify that the app title is present
    expect(find.text('جيماوي'), findsOneWidget);
    
    // Verify that the home screen is displayed
    expect(find.text('Home'), findsOneWidget);
    
    // Verify bottom navigation is present
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('Navigation between tabs works', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Find bottom navigation items
    final bottomNav = find.byType(BottomNavigationBar);
    expect(bottomNav, findsOneWidget);

    // Tap on Workout tab
    await tester.tap(find.text('Workout'));
    await tester.pumpAndSettle();

    // Verify workout screen is shown
    expect(find.text('Workout Module'), findsOneWidget);

    // Tap on Nutrition tab
    await tester.tap(find.text('Nutrition'));
    await tester.pumpAndSettle();

    // Verify nutrition screen is shown
    expect(find.text('Nutrition Module'), findsOneWidget);

    // Tap on History tab
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    // Verify history screen is shown
    expect(find.text('History Module'), findsOneWidget);

    // Tap on Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Verify settings screen is shown
    expect(find.text('Settings'), findsOneWidget);
  });
}