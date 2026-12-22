import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../pages/about_page.dart';
import '../pages/article_detail_page.dart';
import '../pages/articles_page.dart';
import '../pages/career_page.dart';
import '../pages/history_page.dart';
import '../pages/home_page.dart';
import '../pages/project_detail_page.dart';
import '../pages/projects_page.dart';
import '../widgets/app_shell.dart';

CustomTransitionPage<void> _fadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SequentialRouteFade(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
    },
  );
}

/// Strictly sequential route fade so transparent pages never overlap:
/// - Outgoing page fades out completely during the first 38% of the transition.
/// - Incoming page remains at opacity 0 until 44%, then fades in cleanly.
class SequentialRouteFade extends StatefulWidget {
  const SequentialRouteFade({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<SequentialRouteFade> createState() => SequentialRouteFadeState();
}

class SequentialRouteFadeState extends State<SequentialRouteFade> {
  late CurvedAnimation _primaryCurved;
  late CurvedAnimation _secondaryCurved;
  late Animation<double> _secondaryOpacity;

  double get effectiveOpacity => _primaryCurved.value * _secondaryOpacity.value;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _primaryCurved = CurvedAnimation(
      parent: widget.animation,
      curve: const Interval(0.44, 1.0, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0.0, 0.38, curve: Curves.easeOutCubic),
    );
    _secondaryCurved = CurvedAnimation(
      parent: widget.secondaryAnimation,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0.44, 1.0, curve: Curves.easeOutCubic),
    );
    _secondaryOpacity =
        Tween<double>(begin: 1.0, end: 0.0).animate(_secondaryCurved);
  }

  @override
  void didUpdateWidget(covariant SequentialRouteFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.secondaryAnimation != widget.secondaryAnimation) {
      _primaryCurved.dispose();
      _secondaryCurved.dispose();
      _initAnimations();
    }
  }

  @override
  void dispose() {
    _primaryCurved.dispose();
    _secondaryCurved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _primaryCurved,
      child: FadeTransition(
        opacity: _secondaryOpacity,
        child: widget.child,
      ),
    );
  }
}

GoRouter createAppRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            location: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const HomePage(),
            ),
          ),
          GoRoute(
            path: '/about',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const AboutPage(),
            ),
          ),
          GoRoute(
            path: '/career',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const CareerPage(),
            ),
          ),
          GoRoute(
            path: '/projects',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const ProjectsPage(),
            ),
          ),
          GoRoute(
            path: '/projects/:slug',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: ProjectDetailPage(
                slug: state.pathParameters['slug'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/articles',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const ArticlesPage(),
            ),
          ),
          GoRoute(
            path: '/articles/:slug',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: ArticleDetailPage(
                slug: state.pathParameters['slug'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => _fadePage(
              state: state,
              child: const HistoryPage(),
            ),
          ),
          // Alias from original "Blog" concept name to "History"
          GoRoute(
            path: '/blog',
            redirect: (_, _) => '/history',
          ),
        ],
      ),
    ],
  );
}
