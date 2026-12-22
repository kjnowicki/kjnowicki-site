import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kjnowicki_site/app.dart';
import 'package:kjnowicki_site/router/app_router.dart';

void main() {
  testWidgets('Home renders hero, LINKS modal, suggestions, and expands chat on submit',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(router: router));
    await tester.pumpAndSettle();

    // Hero and concept controls
    expect(find.text('Krzysztof Nowicki'), findsOneWidget);
    expect(find.text('QA Tech Lead, problem solver'), findsOneWidget);
    expect(find.text('LINKS'), findsOneWidget);
    expect(find.text('HISTORY'), findsOneWidget);
    expect(find.text('What projects are you working on right now?'), findsOneWidget);
    expect(find.text('Show me your CV'), findsOneWidget);

    // Home button is hidden on Home page (opacity 0 / ignored)
    final homeOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('Home'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(homeOpacity.opacity, 0.0);

    // 1. LINKS opens modal with 3rd party links
    await tester.tap(find.text('LINKS'));
    await tester.pumpAndSettle();
    expect(find.text('External Links'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);

    // Close modal
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('External Links'), findsNothing);

    // 3. Typing filters predefined suggestions
    await tester.enterText(find.byType(TextField), 'flaky');
    await tester.pump();
    expect(find.text('How do you handle flaky tests in CI?'), findsOneWidget);

    // Submitting expands chat upward and streams a response with clickable subpage link
    await tester.tap(find.text('How do you handle flaky tests in CI?'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Collapse'), findsOneWidget);
    expect(find.text('Flaky Test Radar'), findsWidgets);

    // Clicking subpage link shows tooltip with description & "Open in new page" button
    await tester.tap(find.text('Flaky Test Radar').last);
    await tester.pumpAndSettle();
    expect(find.text('Open in new page'), findsWidgets);
    expect(find.text('projects/flaky-test-radar'), findsOneWidget);

    // Still on Home route (did not navigate immediately)
    expect(router.routeInformationProvider.value.uri.path, '/');

    // Dismiss tooltip, then collapse chat back to compact mode
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Collapse'));
    await tester.pumpAndSettle();
    expect(find.text('Krzysztof Nowicki'), findsOneWidget);
    expect(find.textContaining('Expand conversation'), findsOneWidget);
  });

  testWidgets('Bottom nav expands on tap, navigates to subpages, and shows Home button',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(router: router));
    await tester.pumpAndSettle();

    // Tap bottom semicircle hub to expand navigation
    await tester.tap(find.byTooltip('Explore sections'));
    await tester.pumpAndSettle();

    expect(find.text('About me'), findsWidgets);
    expect(find.text('Career'), findsWidgets);
    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Articles'), findsWidgets);

    // Navigate to Projects
    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/projects');
    expect(find.text('Sentinel QA Platform'), findsOneWidget);

    // Home button is now visible in bottom-right
    final homeOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('Home'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(homeOpacity.opacity, 1.0);

    // Navigate into project detail subpage: projects/{project-name}
    await tester.tap(find.text('Sentinel QA Platform'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/projects/sentinel-qa-platform',
    );
    expect(find.text('Architecture Notes'), findsOneWidget);

    // Navigate back home via bottom-right Home button
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
  });

  testWidgets('History page and Article subpage routes work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(router: router));
    await tester.pumpAndSettle();

    // Open History page from Home
    await tester.tap(find.text('HISTORY'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/history');
    expect(find.text('History & Recent Updates'), findsOneWidget);

    // Deep-link directly to an article subpage
    router.go('/articles/taming-flaky-e2e-suites');
    await tester.pumpAndSettle();
    expect(
      find.text('Taming Flaky E2E Suites Without Freezing Feature Delivery'),
      findsOneWidget,
    );
  });

  testWidgets('Route transitions never overlap outgoing and incoming pages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(router: router));
    await tester.pumpAndSettle();

    // Navigate Home -> History and verify zero overlap on every frame
    await tester.tap(find.text('HISTORY'));
    for (var ms = 0; ms <= 260; ms += 20) {
      await tester.pump(const Duration(milliseconds: 20));
      final routeOpacities = tester
          .stateList<SequentialRouteFadeState>(find.byType(SequentialRouteFade))
          .map((s) => s.effectiveOpacity)
          .toList();
      final visibleRoutes = routeOpacities.where((o) => o > 0.001).length;
      expect(
        visibleRoutes,
        lessThanOrEqualTo(1),
        reason: 'Home->History at ${ms}ms had overlapping routes: $routeOpacities',
      );
    }

    await tester.pumpAndSettle();
    expect(find.text('History & Recent Updates'), findsOneWidget);
    expect(find.text('Krzysztof Nowicki'), findsNothing);

    // Navigate History -> Home via bottom-right Home button and verify zero overlap
    await tester.tap(find.text('Home'));
    for (var ms = 0; ms <= 260; ms += 20) {
      await tester.pump(const Duration(milliseconds: 20));
      final routeOpacities = tester
          .stateList<SequentialRouteFadeState>(find.byType(SequentialRouteFade))
          .map((s) => s.effectiveOpacity)
          .toList();
      final visibleRoutes = routeOpacities.where((o) => o > 0.001).length;
      expect(
        visibleRoutes,
        lessThanOrEqualTo(1),
        reason: 'History->Home at ${ms}ms had overlapping routes: $routeOpacities',
      );
    }

    await tester.pumpAndSettle();
    expect(find.text('Krzysztof Nowicki'), findsOneWidget);
    expect(find.text('History & Recent Updates'), findsNothing);
  });
}
