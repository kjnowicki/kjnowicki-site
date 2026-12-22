import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/site_models.dart';
import 'ambient_background.dart';
import 'bottom_nav_fan.dart';
import 'home_floating_button.dart';

/// Persistent application shell shared across all routes:
/// - Smoothly transitions the ambient radial glow color per section
/// - Keeps the expandable BottomNavFan permanently accessible on every page
/// - Displays the Home button in the bottom-right on all non-home pages
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final section = SiteSectionStyle.fromLocation(location);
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
                child: child,
              ),

              // Bottom-right Home button (visible only outside Home)
              Positioned(
                right: 20,
                bottom: 18,
                child: HomeFloatingButton(
                  visible: !isHome,
                  onPressed: () => context.go('/'),
                ),
              ),

              // Persistent bottom-center expandable navigation hub
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNavFan(
                  currentSection: section,
                  onSelectSection: (target) => context.go(target.routePath),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
