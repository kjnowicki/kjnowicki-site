import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';

/// Consistent scrollable container used by all subpages, reserving space for
/// the persistent bottom navigation hub and bottom-right Home button.
///
/// Renders a compact breadcrumb trail at the top:
/// - Section page:  [home icon] -> Section
/// - Detail page:   [home icon] -> Section (underlined link) -> {breadcrumbLeaf}
class SectionPageFrame extends StatelessWidget {
  const SectionPageFrame({
    super.key,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.children,
    this.maxWidth = 920,
    this.breadcrumbLeaf,
  });

  final SiteSection section;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final double maxWidth;
  final String? breadcrumbLeaf;

  static const Key breadcrumbHomeKey = Key('breadcrumb_home');
  static const Key breadcrumbSectionKey = Key('breadcrumb_section');

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenWidth < 640 ? 18.0 : 36.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 28, horizontalPad, 120),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionBreadcrumbs(
                section: section,
                leafLabel: breadcrumbLeaf,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 28),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionBreadcrumbs extends StatelessWidget {
  const _SectionBreadcrumbs({
    required this.section,
    this.leafLabel,
  });

  final SiteSection section;
  final String? leafLabel;

  @override
  Widget build(BuildContext context) {
    final hasLeaf = leafLabel != null && leafLabel!.trim().isNotEmpty;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        _BreadcrumbHomeIcon(
          key: SectionPageFrame.breadcrumbHomeKey,
          onTap: () => context.go('/'),
        ),
        const Icon(
          Icons.arrow_right_alt_rounded,
          size: 16,
          color: AppColors.textMuted,
        ),
        if (hasLeaf) ...[
          _BreadcrumbTextLink(
            key: SectionPageFrame.breadcrumbSectionKey,
            label: section.label,
            onTap: () => context.go(section.routePath),
          ),
          const Icon(
            Icons.arrow_right_alt_rounded,
            size: 16,
            color: AppColors.textMuted,
          ),
          Text(
            leafLabel!,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ] else
          Text(
            section.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _BreadcrumbHomeIcon extends StatefulWidget {
  const _BreadcrumbHomeIcon({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_BreadcrumbHomeIcon> createState() => _BreadcrumbHomeIconState();
}

class _BreadcrumbHomeIconState extends State<_BreadcrumbHomeIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Home',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Icon(
              Icons.home_rounded,
              size: 18,
              color: _hovered ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BreadcrumbTextLink extends StatefulWidget {
  const _BreadcrumbTextLink({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  State<_BreadcrumbTextLink> createState() => _BreadcrumbTextLinkState();
}

class _BreadcrumbTextLinkState extends State<_BreadcrumbTextLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : AppColors.textSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color,
              decoration: TextDecoration.underline,
              decorationColor: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable dark translucent card accented by the active section's color.
class ThemedContentCard extends StatelessWidget {
  const ThemedContentCard({
    super.key,
    required this.section,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  final SiteSection section;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: section.borderColor.withValues(alpha: 0.48),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small dark-colorful tag chip using white text + 2px black stroke.
class SectionColorChip extends StatelessWidget {
  const SectionColorChip({
    super.key,
    required this.label,
    required this.section,
  });

  final String label;
  final SiteSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: section.fillColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: section.borderColor, width: 1.2),
      ),
      child: StrokedText(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Clean, honest empty state rendered when a section has no published entries yet.
class EmptySectionCard extends StatelessWidget {
  const EmptySectionCard({
    super.key,
    required this.section,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  final SiteSection section;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ThemedContentCard(
      section: section,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: section.fillColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: section.borderColor),
                ),
                child: const Icon(
                  Icons.hourglass_empty_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
