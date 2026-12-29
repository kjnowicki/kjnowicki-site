import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';

/// Consistent scrollable container used by all subpages, reserving space for
/// the persistent bottom navigation hub and bottom-right Home button.
class SectionPageFrame extends StatelessWidget {
  const SectionPageFrame({
    super.key,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.children,
    this.maxWidth = 920,
    this.leadingAction,
  });

  final SiteSection section;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final double maxWidth;
  final Widget? leadingAction;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenWidth < 640 ? 18.0 : 36.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 34, horizontalPad, 120),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leadingAction != null) ...[
                leadingAction!,
                const SizedBox(height: 16),
              ],
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: section.fillColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: section.borderColor, width: 1.4),
                ),
                child: StrokedText(
                  section.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 14),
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
