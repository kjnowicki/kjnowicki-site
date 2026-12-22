import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';

/// Persistent bottom-center navigation hub inspired by the concept sketch:
/// - Collapsed: compact semicircular 4-colored wedge button at the bottom edge.
/// - Expanded: fans out into 4 dark-colored buttons:
///   Top row:    About me (dark blue)  |  Career (dark brown)
///   Bottom row: Projects (dark red)  [hub]  Articles (dark green)
/// - Desktop: expands smoothly on hover; Mobile/touch: expands/collapses on tap.
class BottomNavFan extends StatefulWidget {
  const BottomNavFan({
    super.key,
    required this.currentSection,
    required this.onSelectSection,
  });

  final SiteSection currentSection;
  final ValueChanged<SiteSection> onSelectSection;

  @override
  State<BottomNavFan> createState() => _BottomNavFanState();
}

class _BottomNavFanState extends State<BottomNavFan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnim;
  bool _isExpanded = false;
  bool _pinnedByTap = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _expandAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setExpanded(bool expanded) {
    if (_isExpanded == expanded) return;
    setState(() {
      _isExpanded = expanded;
    });
    if (expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onHoverEnter(PointerEnterEvent event) {
    if (event.kind == PointerDeviceKind.mouse) {
      _setExpanded(true);
    }
  }

  void _onHoverExit(PointerExitEvent event) {
    if (event.kind == PointerDeviceKind.mouse && !_pinnedByTap) {
      _setExpanded(false);
    }
  }

  void _onHubTap() {
    final next = !_isExpanded;
    _pinnedByTap = next;
    _setExpanded(next);
  }

  void _handleNavigate(SiteSection section) {
    _pinnedByTap = false;
    _setExpanded(false);
    widget.onSelectSection(section);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 460;
    final outerWidth = compact ? 320.0 : 410.0;
    final topButtonWidth = compact ? 150.0 : 194.0;
    final sideButtonWidth = compact ? 104.0 : 144.0;
    final hubWidth = compact ? 92.0 : 104.0;
    final hubHeight = compact ? 48.0 : 54.0;

    return TapRegion(
      onTapOutside: (_) {
        if (_isExpanded) {
          _pinnedByTap = false;
          _setExpanded(false);
        }
      },
      child: MouseRegion(
        onEnter: _onHoverEnter,
        onExit: _onHoverExit,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedBuilder(
            animation: _expandAnim,
            builder: (context, _) {
              final progress = _expandAnim.value;
              return SizedBox(
                width: outerWidth,
                height: hubHeight + (72 * progress) + 6,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Expanded 4-quadrant buttons (only interactive when visible)
                    if (progress > 0.01)
                      Positioned(
                        bottom: 0,
                        width: outerWidth,
                        height: hubHeight + 66,
                        child: IgnorePointer(
                          ignoring: progress < 0.2,
                          child: Opacity(
                            opacity: progress.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: 0.78 + (0.22 * progress),
                              alignment: Alignment.bottomCenter,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Top row: About me (Blue) | Career (Brown)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _NavTileButton(
                                        section: SiteSection.about,
                                        width: topButtonWidth,
                                        height: 52,
                                        isActive: widget.currentSection ==
                                            SiteSection.about,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(14),
                                          topRight: Radius.circular(6),
                                          bottomLeft: Radius.circular(6),
                                          bottomRight: Radius.circular(4),
                                        ),
                                        onTap: () =>
                                            _handleNavigate(SiteSection.about),
                                      ),
                                      const SizedBox(width: 6),
                                      _NavTileButton(
                                        section: SiteSection.career,
                                        width: topButtonWidth,
                                        height: 52,
                                        isActive: widget.currentSection ==
                                            SiteSection.career,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(6),
                                          topRight: Radius.circular(14),
                                          bottomLeft: Radius.circular(4),
                                          bottomRight: Radius.circular(6),
                                        ),
                                        onTap: () =>
                                            _handleNavigate(SiteSection.career),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // Bottom row: Projects (Red) | [gap for hub] | Articles (Green)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _NavTileButton(
                                        section: SiteSection.projects,
                                        width: sideButtonWidth,
                                        height: hubHeight - 2,
                                        isActive: widget.currentSection ==
                                            SiteSection.projects,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(6),
                                          topRight: Radius.circular(18),
                                          bottomLeft: Radius.circular(14),
                                          bottomRight: Radius.circular(4),
                                        ),
                                        onTap: () => _handleNavigate(
                                            SiteSection.projects),
                                      ),
                                      SizedBox(width: hubWidth + 10),
                                      _NavTileButton(
                                        section: SiteSection.articles,
                                        width: sideButtonWidth,
                                        height: hubHeight - 2,
                                        isActive: widget.currentSection ==
                                            SiteSection.articles,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(18),
                                          topRight: Radius.circular(6),
                                          bottomLeft: Radius.circular(4),
                                          bottomRight: Radius.circular(14),
                                        ),
                                        onTap: () => _handleNavigate(
                                            SiteSection.articles),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Center semicircular 4-slice trigger hub (always visible)
                    Semantics(
                      button: true,
                      label: _isExpanded
                          ? 'Collapse navigation menu'
                          : 'Expand navigation menu',
                      child: Tooltip(
                        message: _isExpanded
                            ? 'Click to collapse navigation'
                            : 'Explore sections',
                        waitDuration: const Duration(milliseconds: 500),
                        child: GestureDetector(
                          onTap: _onHubTap,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: hubWidth,
                              height: hubHeight,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(hubWidth / 2),
                                  bottom: const Radius.circular(8),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                  if (_isExpanded)
                                    BoxShadow(
                                      color: Colors.white
                                          .withValues(alpha: 0.14),
                                      blurRadius: 14,
                                      spreadRadius: 1,
                                    ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: _SemicircleHubPainter(
                                  activeSection: widget.currentSection,
                                  isExpanded: _isExpanded,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavTileButton extends StatefulWidget {
  const _NavTileButton({
    required this.section,
    required this.width,
    required this.height,
    required this.isActive,
    required this.borderRadius,
    required this.onTap,
  });

  final SiteSection section;
  final double width;
  final double height;
  final bool isActive;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  State<_NavTileButton> createState() => _NavTileButtonState();
}

class _NavTileButtonState extends State<_NavTileButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fill = widget.section.fillColor;
    final border = widget.section.borderColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: widget.width,
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _hovered || widget.isActive
                ? Color.lerp(fill, border, 0.25)
                : fill,
            borderRadius: widget.borderRadius,
            border: Border.all(
              color: widget.isActive
                  ? Colors.white.withValues(alpha: 0.9)
                  : border,
              width: widget.isActive ? 2.0 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
              if (_hovered || widget.isActive)
                BoxShadow(
                  color: border.withValues(alpha: 0.35),
                  blurRadius: 14,
                  spreadRadius: 0.5,
                ),
            ],
          ),
          child: StrokedText(
            widget.section.label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _SemicircleHubPainter extends CustomPainter {
  const _SemicircleHubPainter({
    required this.activeSection,
    required this.isExpanded,
  });

  final SiteSection activeSection;
  final bool isExpanded;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 2);
    final radius = math.min(size.width / 2 - 2, size.height - 4);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 4 wedges across the upper 180° arc (from π to 2π):
    // 1. Projects (Red)   : π      -> 5π/4
    // 2. About me (Blue)  : 5π/4   -> 3π/2
    // 3. Career (Brown)   : 3π/2   -> 7π/4
    // 4. Articles (Green) : 7π/4   -> 2π
    final slices = [
      (SiteSection.projects, AppColors.redDark, AppColors.redBorder),
      (SiteSection.about, AppColors.blueDark, AppColors.blueBorder),
      (SiteSection.career, AppColors.brownDark, AppColors.brownBorder),
      (SiteSection.articles, AppColors.greenDark, AppColors.greenBorder),
    ];

    const sweep = math.pi / 4;
    for (var i = 0; i < slices.length; i++) {
      final (section, darkColor, accentColor) = slices[i];
      final startAngle = math.pi + (i * sweep);
      final isSelected = activeSection == section;

      final fillPaint = Paint()
        ..color = isSelected
            ? Color.lerp(darkColor, accentColor, 0.45)!
            : Color.lerp(darkColor, accentColor, isExpanded ? 0.22 : 0.10)!
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweep, true, fillPaint);

      // Subtle inner rim highlight per slice
      final arcBorderPaint = Paint()
        ..color = accentColor.withValues(alpha: isSelected ? 0.95 : 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.2 : 1.4;
      canvas.drawArc(rect, startAngle, sweep, false, arcBorderPaint);
    }

    // Spokes & outer semicircle outline
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: isExpanded ? 0.85 : 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawArc(rect, math.pi, math.pi, false, linePaint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      linePaint,
    );

    for (var i = 1; i < 4; i++) {
      final angle = math.pi + (i * sweep);
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, end, linePaint);
    }

    // Small center pivot dot
    canvas.drawCircle(
      center,
      3.0,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _SemicircleHubPainter oldDelegate) {
    return oldDelegate.activeSection != activeSection ||
        oldDelegate.isExpanded != isExpanded;
  }
}
