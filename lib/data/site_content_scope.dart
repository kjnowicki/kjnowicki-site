import 'package:flutter/widgets.dart';
import 'site_content_repository.dart';

/// InheritedWidget providing [SiteContentRepository] throughout the app.
class SiteContentScope extends InheritedWidget {
  const SiteContentScope({
    super.key,
    required this.content,
    required super.child,
  });

  final SiteContentRepository content;

  static SiteContentRepository of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SiteContentScope>();
    assert(
      scope != null,
      'SiteContentScope not found in widget tree. Ensure KjNowickiApp wraps the tree in SiteContentScope.',
    );
    return scope!.content;
  }

  @override
  bool updateShouldNotify(covariant SiteContentScope oldWidget) {
    return !identical(content, oldWidget.content);
  }
}
