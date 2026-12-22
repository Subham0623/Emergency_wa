import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:emergency_wa/main.dart';
import 'package:emergency_wa/providers/app_state.dart';
import 'package:emergency_wa/screens/emergency_pages.dart';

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

    final homeMapStart = tester.getRect(
      find.byKey(const Key('home-map-preview')),
    );
    await tester.tap(find.text('What to do').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final homeMapDuringTransition = tester.getRect(
      find.byKey(const Key('home-map-preview')),
    );
    expect(homeMapDuringTransition.left, closeTo(homeMapStart.left, 0.1));
    final warningMapDuringTransition = tester.getRect(
      find.byKey(const Key('warning-detail-map')),
    );
    expect(find.byKey(const Key('warning-detail-map')), findsOneWidget);
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-map-preview')), findsNothing);
    expect(
      warningMapDuringTransition.left,
      greaterThan(
        tester.getRect(find.byKey(const Key('warning-detail-map'))).left,
      ),
    );
    expect(find.textContaining('Affected area'), findsOneWidget);
    expect(find.text('Read aloud'), findsOneWidget);

    final warningMapRest = tester.getRect(
      find.byKey(const Key('warning-detail-map')),
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.getRect(find.byKey(const Key('warning-detail-map'))).left,
      greaterThan(warningMapRest.left),
    );
    expect(
      tester.getRect(find.byKey(const Key('home-map-preview'))).left,
      closeTo(homeMapStart.left, 0.1),
    );
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warning-detail-map')), findsNothing);

    await tester.tap(find.text('What to do').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('warning-detail-map')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-zoom-controls')), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Alert type'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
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
    expect(find.text('Home zone'), findsOneWidget);

    await tester.tap(find.text('Add a watch zone'));
    await tester.pumpAndSettle();
    expect(find.text('Keep track of warnings around a place.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Midland');
    await tester.ensureVisible(find.text('Location'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Midland, WA');
    await tester.pump();
    expect(
      tester
          .widgetList<TextField>(find.byType(TextField))
          .first
          .controller
          ?.text,
      'Midland',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
      'Midland, WA',
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save watch zone'),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Save watch zone'));
    await tester.pumpAndSettle();
    expect(find.text('Midland has been saved'), findsOneWidget);
    expect(find.text('Midland, WA'), findsNWidgets(2));
    await tester.tap(find.text('View my watch zones'));
    await tester.pumpAndSettle();
    expect(find.text('Midland'), findsOneWidget);
    expect(find.text('Manage watch zone'), findsNWidgets(2));
    await tester.ensureVisible(find.text('Manage watch zone').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage watch zone').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 km'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('5 km radius · Alerts on'), findsOneWidget);
  });

  testWidgets('place search opens results and a location detail page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'main screen layout');

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'search start layout');
    expect(find.text('Find a place'), findsOneWidget);
    expect(find.text('Margaret River WA'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'perth');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'search results layout');
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('South Perth WA'), findsOneWidget);
    await tester.tap(find.text('Perth WA'));
    await tester.pumpAndSettle();
    final locationLayoutError = tester.takeException();
    expect(locationLayoutError, isNull, reason: 'location layout');
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('No warnings in this area'), findsOneWidget);

    await tester.tap(find.text('Add as watch zone'));
    await tester.pumpAndSettle();
    expect(find.text('Push notifications are disabled'), findsOneWidget);
    expect(find.text('Included alerts'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller?.text,
      'Home',
    );
    await tester.ensureVisible(find.text('Location'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller?.text,
      '27 St Georges Terrace\nPerth WA 6000',
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('Save watch zone'), findsOneWidget);
    await tester.tap(find.text('Save watch zone'));
    await tester.pumpAndSettle();
    expect(find.text('Home has been saved'), findsOneWidget);
  });

  testWidgets('view nearby returns to the main map page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'perth');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perth WA'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View nearby'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View nearby'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency WA'), findsOneWidget);
    expect(find.text('Bushfire near Wanneroo'), findsOneWidget);
  });

  testWidgets('inbox shows welcome messages and watch zone actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.tap(find.text('Inbox'));
    await tester.pump();
    expect(tester.getRect(find.text('Alerts inbox')).left, closeTo(16, 0.1));
    await tester.pumpAndSettle();
    expect(find.text('Alerts inbox'), findsOneWidget);
    expect(find.text('Updated just now'), findsOneWidget);
    expect(
      find.text('Access your watch zones\non all devices'),
      findsOneWidget,
    );
    expect(find.text('Welcome to emergency WA'), findsOneWidget);
    expect(
      find.text('Alerts for your watch zones also appear here.'),
      findsOneWidget,
    );
    expect(find.text('Manage watch zones'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency WA'), findsOneWidget);
    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox is up to date.'), findsOneWidget);
    await tester.tap(find.text('Manage watch zones'));
    await tester.pumpAndSettle();
    expect(find.text('Home zone'), findsOneWidget);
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

    final callButtonSize = tester.getSize(
      find.byKey(const Key('call-000-button')),
    );
    expect(callButtonSize.width, closeTo(112, 0.01));
    expect(callButtonSize.height, closeTo(44, 0.01));

    await tester.tap(find.text('Call 000').first);
    await tester.pumpAndSettle();
    expect(find.text('Emergency call'), findsOneWidget);
    expect(find.text('Call 000?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('map page uses the local illustrated map', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const EmergencyWaApp(),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('home-map-preview')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-map-preview')));
    await tester.pumpAndSettle();

    expect(find.text('Perth'), findsWidgets);
    expect(find.text('Perth area · sample locations only'), findsOneWidget);
    final alertTypeButton = tester.getRect(
      find.widgetWithText(OutlinedButton, 'Alert type'),
    );
    final mapBounds = tester.getRect(find.byKey(const Key('local-map-canvas')));
    expect(alertTypeButton.bottom, lessThanOrEqualTo(mapBounds.top));
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    final zoomControls = tester.getRect(
      find.byKey(const Key('map-zoom-controls')),
    );
    expect(mapBounds.right - zoomControls.right, closeTo(12, 1));
    expect(zoomControls.top - mapBounds.top, closeTo(12, 1));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image == const AssetImage('assets/images/zoomin.png'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image == const AssetImage('assets/images/zoomout.png'),
      ),
      findsOneWidget,
    );
    final mapTransform = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    await tester.tap(find.byTooltip('Zoom in'));
    expect(mapTransform.value.getMaxScaleOnAxis(), closeTo(1.25, 0.01));
    await tester.sendKeyEvent(LogicalKeyboardKey.minus);
    expect(mapTransform.value.getMaxScaleOnAxis(), closeTo(1, 0.01));

    await tester.tap(find.byKey(const Key('local-map-canvas')));
    await tester.pumpAndSettle();
    expect(find.text('Read aloud'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
    expect(find.text('Warnings near you'), findsOneWidget);
  });

  testWidgets('alert type sheet scrolls on short screens', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapAlertsPage(
            category: 0,
            warnings: const [],
            onBack: () {},
            onCategorySelected: (_) {},
            onWarningSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Alert type'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Total fire bans in force'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Close'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Close'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
