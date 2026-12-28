import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';

/// Interactive tooltip/popover displayed when the user clicks a subpage link
/// inside a chat response. Shows the page description and an explicit button
/// to open the link in a new page (does NOT navigate immediately on click).
class SubpageLinkTooltip {
  SubpageLinkTooltip._();

  static OverlayEntry? _activeEntry;

  static void dismiss() {
    _activeEntry?.remove();
    _activeEntry = null;
  }

  static void show({
    required BuildContext context,
    required SubpagePreview preview,
    required Offset globalPosition,
  }) {
    dismiss();

    final overlay = Overlay.of(context);
    final screen = MediaQuery.sizeOf(context);
    const cardWidth = 340.0;
    const estimatedHeight = 220.0;

    final left = (globalPosition.dx - cardWidth / 2)
        .clamp(16.0, (screen.width - cardWidth - 16.0).clamp(16.0, screen.width));
    final preferAbove = globalPosition.dy > estimatedHeight + 48;
    final top = preferAbove
        ? (globalPosition.dy - estimatedHeight - 12).clamp(16.0, screen.height - 200)
        : (globalPosition.dy + 16).clamp(16.0, screen.height - estimatedHeight - 16);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            // Tap outside to dismiss
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: dismiss,
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: cardWidth,
              child: Material(
                color: Colors.transparent,
                child: _TooltipCard(
                  preview: preview,
                  onClose: dismiss,
                  onOpenInNewPage: () async {
                    dismiss();
                    await _openRouteInNewPage(preview.routePath);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static Future<void> _openRouteInNewPage(String routePath) async {
    final normalized = routePath.startsWith('/') ? routePath : '/$routePath';
    final base = Uri.base;

    // Construct a hash-based deep link relative to the current web host so it
    // opens the exact subpage in a new browser tab both locally and on static hosts.
    final targetUri = Uri(
      scheme: base.scheme.isEmpty ? 'https' : base.scheme,
      userInfo: base.userInfo,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: base.path.isEmpty ? '/' : base.path,
      fragment: normalized,
    );

    await launchUrl(
      targetUri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }
}

class _TooltipCard extends StatelessWidget {
  const _TooltipCard({
    required this.preview,
    required this.onClose,
    required this.onOpenInNewPage,
  });

  final SubpagePreview preview;
  final VoidCallback onClose;
  final VoidCallback onOpenInNewPage;

  @override
  Widget build(BuildContext context) {
    final section = preview.section;
    final accentFill = section.fillColor;
    final accentBorder = section.borderColor;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: child,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.72),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: accentBorder.withValues(alpha: 0.22),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentFill,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: accentBorder),
                  ),
                  child: StrokedText(
                    section.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    preview.path,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              preview.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              preview.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: onOpenInNewPage,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: accentFill,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accentBorder, width: 1.4),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StrokedText(
                          'Open in new page',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(
                          Icons.open_in_new_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
