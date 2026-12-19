import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:emergency_wa/main.dart';
import 'package:emergency_wa/providers/app_state.dart';

void main() {
  testWidgets('home opens warning details', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    expect(find.text('Emergency WA'), findsOneWidget);
    expect(find.text('Bushfire near Wanneroo'), findsOneWidget);

    await tester.tap(find.text('What to do').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Affected area'), findsOneWidget);
    expect(find.text('Read aloud'), findsOneWidget);
  });

  testWidgets('fire danger and fire bans have day selectors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('Fire danger').first);
    await tester.pumpAndSettle();
    expect(find.text('High in Perth today'), findsOneWidget);
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(find.text('High in Perth tomorrow'), findsOneWidget);

    await tester.tap(find.text('Fire bans').first);
    await tester.pumpAndSettle();
    expect(find.text('No total fire ban\nin Perth tomorrow'), findsOneWidget);
  });

  testWidgets('menu opens watch zones and allows adding a place', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watch zones'));
    await tester.pumpAndSettle();
    expect(find.text('No watch zones yet'), findsOneWidget);

    await tester.tap(find.text('Add a watch zone'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Midland');
    await tester.tap(find.text('Add zone'));
    await tester.pumpAndSettle();
    expect(find.text('Midland'), findsOneWidget);
  });

  testWidgets('inbox displays its empty state', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('call 000 opens a confirmation page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('Call 000').first);
    await tester.pumpAndSettle();
    expect(find.text('Emergency call'), findsOneWidget);
    expect(find.text('Call 000?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('map page displays the Western Australia map asset', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('View alerts on map'));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Map preview · sample locations only'), findsOneWidget);
  });
}
