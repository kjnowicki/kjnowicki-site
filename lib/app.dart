import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class KjNowickiApp extends StatefulWidget {
  const KjNowickiApp({
    super.key,
    this.router,
  });

  final GoRouter? router;

  @override
  State<KjNowickiApp> createState() => _KjNowickiAppState();
}

class _KjNowickiAppState extends State<KjNowickiApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Krzysztof Nowicki — QA Tech Lead',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      routerConfig: _router,
    );
  }
}
