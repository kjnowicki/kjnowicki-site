import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kjnowicki_site/app.dart';
import 'package:kjnowicki_site/data/site_content_repository.dart';
import 'package:kjnowicki_site/router/app_router.dart';
import 'package:kjnowicki_site/widgets/bottom_nav_fan.dart';
import 'package:kjnowicki_site/widgets/section_page_frame.dart';

void main() {
  late SiteContentRepository realContent;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    realContent = await SiteContentRepository.loadFromAssets();
  });

  testWidgets(
      'Home renders real content, LINKS modal, local KB chat, and zero mock labels',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(content: realContent, router: router));
    await tester.pumpAndSettle();

    // Hero and concept controls loaded from content/profile.json
    expect(find.text(realContent.profile.ownerName), findsOneWidget);
    expect(find.text(realContent.profile.ownerTagline), findsOneWidget);
    expect(find.text('LINKS'), findsOneWidget);
    expect(find.text('HISTORY'), findsOneWidget);
    expect(
      find.text('What projects are you working on right now?'),
      findsOneWidget,
    );
    expect(find.text('How do you work under pressure?'), findsOneWidget);

    // Home button is hidden on Home page (opacity 0 / ignored)
    final homeOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('Home'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(homeOpacity.opacity, 0.0);

    // 1. LINKS opens modal with real verified links from content/links.json
    await tester.tap(find.text('LINKS'));
    await tester.pumpAndSettle();
    expect(find.text(realContent.linksDirectory.modalTitle), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('PredictBall'), findsOneWidget);

    // Close modal
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text(realContent.linksDirectory.modalTitle), findsNothing);

    // 2. Typing filters active predefined suggestions
    await tester.enterText(find.byType(TextField), 'predictball');
    await tester.pump();
    expect(
      find.text('Tell me about PredictBall and its E2E pipeline'),
      findsOneWidget,
    );

    // Submitting expands chat upward and streams a real Site KB response
    await tester.tap(
      find.text('Tell me about PredictBall and its E2E pipeline'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Collapse'), findsOneWidget);
    expect(find.text('Site KB'), findsOneWidget);
    expect(find.textContaining('Mock'), findsNothing);

    // Clicking subpage link chip shows tooltip with description & "Open in new page"
    final projectChip = find.text('PredictBall').last;
    expect(projectChip, findsOneWidget);
    await tester.ensureVisible(projectChip);
    await tester.pumpAndSettle();
    await tester.tap(projectChip);
    await tester.pumpAndSettle();
    expect(find.text('Open in new page'), findsWidgets);
    expect(find.text('projects/predictball'), findsOneWidget);

    // Still on Home route (did not navigate immediately)
    expect(router.routeInformationProvider.value.uri.path, '/');

    // Dismiss tooltip, then collapse chat back to compact mode
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Collapse'));
    await tester.pumpAndSettle();
    expect(find.text(realContent.profile.ownerName), findsOneWidget);
    expect(find.textContaining('Expand conversation'), findsOneWidget);
  });

  testWidgets(
      'Bottom nav renders real Projects, Career with Education/Certs, About perspectives, and honest empty Articles',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(content: realContent, router: router));
    await tester.pumpAndSettle();

    // Tap bottom semicircle hub to expand navigation
    await tester.tap(find.byKey(BottomNavFan.hubKey));
    await tester.pumpAndSettle();

    expect(find.text('About me'), findsWidgets);
    expect(find.text('Career'), findsWidgets);
    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Articles'), findsWidgets);
    expect(find.byKey(BottomNavFan.homeIconKey), findsOneWidget);
    // Redundant collapse tooltip has been removed
    expect(find.byTooltip('Click to collapse navigation'), findsNothing);

    // Navigate to Projects and verify all 5 real projects exist
    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/projects');
    expect(find.text('PredictBall'), findsOneWidget);
    expect(find.text('Snowball — LoL Challenges'), findsOneWidget);
    expect(find.text('Membedder'), findsOneWidget);
    expect(find.text('Intergalactic Ninja'), findsOneWidget);
    expect(find.text('kjnowicki-site & Web Evolution'), findsOneWidget);

    // Home button is now visible in bottom-right
    final homeOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.text('Home'),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(homeOpacity.opacity, 1.0);

    // Navigate into PredictBall detail subpage and verify Breadcrumbs + Markdown + Live Site button
    await tester.tap(find.text('PredictBall'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/projects/predictball',
    );
    expect(find.byKey(SectionPageFrame.breadcrumbHomeKey), findsOneWidget);
    expect(find.byKey(SectionPageFrame.breadcrumbSectionKey), findsOneWidget);
    // Both breadcrumb leaf and main page title render PredictBall
    expect(find.text('PredictBall'), findsNWidgets(2));
    // Redundant pill badge and separate back button are gone
    expect(find.text('PROJECTS'), findsNothing);
    expect(find.text('All Projects'), findsNothing);
    expect(find.text('Live Site'), findsOneWidget);
    expect(find.text('Full-Lifecycle Engineering & Quality Gates'), findsOneWidget);

    // Clicking the underlined Projects breadcrumb returns to /projects
    await tester.tap(find.byKey(SectionPageFrame.breadcrumbSectionKey));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/projects');

    // Clicking the Home icon breadcrumb returns to /
    await tester.tap(find.byKey(SectionPageFrame.breadcrumbHomeKey));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');

    // Career page renders IBM role, Education, and Certifications
    router.go('/career');
    await tester.pumpAndSettle();
    expect(find.text('QA Tech Lead'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Certifications'), findsOneWidget);
    expect(
      find.text('ISTQB Certified Tester — Advanced Level Agile Technical Tester'),
      findsOneWidget,
    );

    // About page renders clickable Table of Contents and zero plural typo
    router.go('/about');
    await tester.pumpAndSettle();
    expect(find.text('On this page'), findsOneWidget);
    expect(find.byKey(const Key('about_toc_under-pressure')), findsOneWidget);
    expect(find.textContaining('Strong believers'), findsNothing);
    await tester.tap(find.byKey(const Key('about_toc_under-pressure')));
    await tester.pumpAndSettle();
    expect(
      find.text('Navigating Constraints & High-Pressure Delivery'),
      findsNWidgets(2), // TOC link + section card heading
    );

    // Articles page shows honest empty state when articles.json is empty
    router.go('/articles');
    await tester.pumpAndSettle();
    if (realContent.articles.isEmpty) {
      expect(find.text('Writing in progress'), findsOneWidget);
    }

    // Navigate back home via bottom-right Home button
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
  });

  testWidgets('Route transitions never overlap outgoing and incoming pages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(content: realContent, router: router));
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
    expect(find.text(realContent.historyData.title), findsOneWidget);
    expect(find.text(realContent.profile.ownerName), findsNothing);

    // History defaults to Milestone + Personal subset (Site Update entries hidden until toggled)
    expect(find.text('Joined IBM as QA Tech Lead'), findsOneWidget);
    expect(
      find.text('Earned ISTQB Advanced Level Agile Technical Tester certification'),
      findsOneWidget,
    );
    expect(
      find.text('Initialized new Flutter Web personal site & interactive chat shell'),
      findsNothing,
    );

    // Toggling Site Update adds it to the active subset alongside Milestone + Personal
    await tester.tap(find.byKey(const Key('history_filter_Site Update')));
    await tester.pumpAndSettle();
    expect(find.text('Joined IBM as QA Tech Lead'), findsOneWidget);
    expect(
      find.text('Initialized new Flutter Web personal site & interactive chat shell'),
      findsOneWidget,
    );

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
    expect(find.text(realContent.profile.ownerName), findsOneWidget);
    expect(find.text(realContent.historyData.title), findsNothing);
  });

  testWidgets(
      'BottomNavFan expands only on semicircle hover, hides floating Home when expanded, and runs/stops idle animation',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: '/career');
    await tester.pumpWidget(KjNowickiApp(content: realContent, router: router));
    await tester.pumpAndSettle();

    // Floating Home button is visible on /career when nav is collapsed
    AnimatedOpacity floatingHomeOpacity() => tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('Home'),
            matching: find.byType(AnimatedOpacity),
          ),
        );
    expect(floatingHomeOpacity().opacity, 1.0);

    // 1. Hovering to the left/right of the semicircle (old bug zone) must NOT expand nav
    final hubCenter = tester.getCenter(find.byKey(BottomNavFan.hubKey));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset(hubCenter.dx - 110, hubCenter.dy));
    await tester.pumpAndSettle();
    expect(find.byKey(BottomNavFan.homeIconKey), findsNothing);
    expect(floatingHomeOpacity().opacity, 1.0);

    // 2. Idle animation triggers after 5s when unhovered & collapsed
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    final hubTransformMidIdle = tester.widget<Transform>(
      find.descendant(
        of: find.byKey(BottomNavFan.hubKey),
        matching: find.byType(Transform),
      ),
    );
    expect(hubTransformMidIdle.transform.getMaxScaleOnAxis(), greaterThan(1.0));

    // 3. Hovering inside the semicircle stops idle pulse, expands nav, and hides floating Home
    await mouse.moveTo(Offset(hubCenter.dx, hubCenter.dy + 4));
    await tester.pumpAndSettle();
    expect(find.byKey(BottomNavFan.homeIconKey), findsOneWidget);
    expect(floatingHomeOpacity().opacity, 0.0);

    // Idle scale resets back to 1.0 immediately on hover
    final hubTransformHovered = tester.widget<Transform>(
      find.descendant(
        of: find.byKey(BottomNavFan.hubKey),
        matching: find.byType(Transform),
      ),
    );
    expect(
      hubTransformHovered.transform.getMaxScaleOnAxis(),
      closeTo(1.0, 0.001),
    );

    // 4. Moving cursor out collapses nav and reveals bottom-right Home button again
    await mouse.moveTo(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(BottomNavFan.homeIconKey), findsNothing);
    expect(floatingHomeOpacity().opacity, 1.0);

    // 5. Re-open via semicircle hover and click top-center Home icon to navigate home
    await mouse.moveTo(Offset(hubCenter.dx, hubCenter.dy + 4));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(BottomNavFan.homeIconKey));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');

    await mouse.removePointer();
  });

  testWidgets(
      'Chat keeps constant suggestion counts (5 home / 3 expanded), renders clickable external links, and scrolls to bottom on re-expand',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter();
    await tester.pumpWidget(KjNowickiApp(content: realContent, router: router));
    await tester.pumpAndSettle();

    // Compact Home shows exactly 5 suggestions initially and still 5 when typing unmatched text
    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(6)); // 1 prompt '>' + 5 rows
    await tester.enterText(find.byType(TextField), 'zzzzzzunmatched');
    await tester.pump();
    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(6));
    expect(find.text('Press Enter to ask directly'), findsOneWidget);

    // Ask for links so external URLs are printed and rendered as clickable links
    await tester.enterText(find.byType(TextField), 'Where can I find your profiles and live apps?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    // External URLs rendered as clickable link widgets (not plain dead text)
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.link == true,
      ),
      findsWidgets,
    );

    // Typing in expanded mode shows exactly 3 suggestions
    await tester.enterText(find.byType(TextField), 'ibm');
    await tester.pump();
    final expandedPanel = find.byKey(const Key('expanded_suggestions_panel'));
    expect(expandedPanel, findsOneWidget);
    expect(
      find.descendant(
        of: expandedPanel,
        matching: find.byIcon(Icons.chevron_right_rounded),
      ),
      findsNWidgets(3),
    );

    // Submit several messages so the chat ListView becomes scrollable
    await tester.tap(find.text('Show me your CV and IBM experience'));
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'How do you work under pressure?');
    await tester.tap(find.byTooltip('Submit query'));
    await tester.pump();
    await tester.pumpAndSettle();

    // Collapse then re-expand: scroll position must jump to latest entry (bottom)
    await tester.tap(find.text('Collapse'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Expand conversation'));
    await tester.pumpAndSettle();

    final listView = tester.widget<ListView>(
      find.byKey(const Key('chat_message_list')),
    );
    final controller = listView.controller!;
    expect(controller.position.maxScrollExtent, greaterThan(0));
    expect(
      controller.offset,
      closeTo(controller.position.maxScrollExtent, 2.0),
    );
  });
}
