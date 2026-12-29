import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/site_models.dart';
import 'ambient_background.dart';
import 'bottom_nav_fan.dart';
import 'home_floating_button.dart';

/// Persistent application shell shared across all routes:
/// - Smoothly transitions the ambient radial glow color per section
/// - Keeps the expandable BottomNavFan permanently accessible on every page
/// - Displays the bottom-right Home button on non-home pages, hiding it while
///   BottomNavFan is expanded (where Home is available in the top-center row)
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _navExpanded = false;

  @override
  Widget build(BuildContext context) {
    final section = SiteSectionStyle.fromLocation(widget.location);
    final isHome = section == SiteSection.home;

    return Scaffold(
      body: AmbientBackground(
        section: section,
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Active route page content
              Positioned.fill(
                child: widget.child,
              ),

              // Bottom-right Home button (visible outside Home & only when nav fan is collapsed)
              Positioned(
                right: 20,
                bottom: 18,
                child: HomeFloatingButton(
                  visible: !isHome && !_navExpanded,
                  onPressed: () => context.go('/'),
                ),
              ),

              // Persistent bottom-center expandable navigation hub
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNavFan(
                  currentSection: section,
                  onSelectSection: (target) => context.go(target.routePath),
                  onExpandedChanged: (expanded) {
                    if (_navExpanded != expanded) {
                      setState(() => _navExpanded = expanded);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
