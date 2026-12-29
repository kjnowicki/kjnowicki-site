import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';
import 'stroked_text.dart';

/// Persistent bottom-center navigation hub:
/// - Collapsed: compact semicircular 4-colored wedge trigger at the bottom edge.
///   Only hovering inside the actual semicircle arc expands the menu on desktop.
/// - Expanded: fans out into 4 section buttons plus a center top-row Home icon:
///   Top row:    About me (Blue) | [Home Icon] | Career (Brown)
///   Bottom row: Projects (Red)  |    [hub]    | Articles (Green)
/// - Selected section button and its matching semicircle slice shift to a much
///   darker shade of their section color.
/// - Idle prompt: every 5 seconds while collapsed & unhovered, plays a 2-second
///   gentle grow + left-to-right color sweep across the semicircle wedges.
class BottomNavFan extends StatefulWidget {
  const BottomNavFan({
    super.key,
    required this.currentSection,
    required this.onSelectSection,
    this.onExpandedChanged,
  });

  final SiteSection currentSection;
  final ValueChanged<SiteSection> onSelectSection;
  final ValueChanged<bool>? onExpandedChanged;

  static const Key hubKey = Key('bottom_nav_hub');
  static const Key homeIconKey = Key('nav_fan_home_button');

  @override
  State<BottomNavFan> createState() => _BottomNavFanState();
}

class _BottomNavFanState extends State<BottomNavFan>
    with TickerProviderStateMixin {
  static const Duration _idleInterval = Duration(seconds: 5);
  static const Duration _idleDuration = Duration(seconds: 2);

  late final AnimationController _controller;
  late final Animation<double> _expandAnim;
  late final AnimationController _idleController;

  Timer? _idleTimer;
  bool _isExpanded = false;
  bool _pinnedByTap = false;
  bool _hubHovered = false;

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
    _idleController = AnimationController(
      vsync: this,
      duration: _idleDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _idleController.value = 0.0;
          _scheduleIdlePrompt();
        }
      });

    _scheduleIdlePrompt();
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _idleController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _scheduleIdlePrompt() {
    _idleTimer?.cancel();
    if (_isExpanded || _hubHovered) return;
    _idleTimer = Timer(_idleInterval, () {
      if (!mounted || _isExpanded || _hubHovered) return;
      _idleController.forward(from: 0.0);
    });
  }

  void _stopIdlePrompt() {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_idleController.isAnimating || _idleController.value != 0.0) {
      _idleController.stop();
      _idleController.value = 0.0;
    }
  }

  void _setExpanded(bool expanded) {
    if (_isExpanded == expanded) return;
    setState(() {
      _isExpanded = expanded;
    });
    widget.onExpandedChanged?.call(expanded);
    if (expanded) {
      _stopIdlePrompt();
      _controller.forward();
    } else {
      _controller.reverse();
      if (!_hubHovered) {
        _scheduleIdlePrompt();
      }
    }
  }

  bool _isInsideSemicircle(Offset localPos, double width, double height) {
    final center = Offset(width / 2, height - 2);
    final radius = math.min(width / 2 - 2, height - 4);
    if (localPos.dy > center.dy + 2) return false;
    return (localPos - center).distance <= radius + 2;
  }

  void _onHubPointerMove(
    PointerEvent event,
    double hubWidth,
    double hubHeight,
  ) {
    if (event.kind != PointerDeviceKind.mouse) return;
    final inside = _isInsideSemicircle(event.localPosition, hubWidth, hubHeight);
    if (inside && !_hubHovered) {
      _hubHovered = true;
      _stopIdlePrompt();
      _setExpanded(true);
    } else if (!inside && _hubHovered && !_isExpanded) {
      _hubHovered = false;
      _scheduleIdlePrompt();
    }
  }

  void _onHubPointerExit(PointerExitEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    _hubHovered = false;
    if (!_isExpanded) {
      _scheduleIdlePrompt();
    }
  }

  void _onExpandedAreaExit(PointerExitEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    _hubHovered = false;
    if (!_pinnedByTap) {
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
    _hubHovered = false;
    _setExpanded(false);
    widget.onSelectSection(section);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 460;
    final outerWidth = compact ? 330.0 : 416.0;
    final homeButtonWidth = compact ? 46.0 : 52.0;
    const topGap = 6.0;
    final topButtonWidth = (outerWidth - homeButtonWidth - (topGap * 2)) / 2;
    final sideButtonWidth = compact ? 108.0 : 146.0;
    final hubWidth = compact ? 92.0 : 104.0;
    final hubHeight = compact ? 48.0 : 54.0;

    return TapRegion(
      onTapOutside: (_) {
        if (_isExpanded) {
          _pinnedByTap = false;
          _hubHovered = false;
          _setExpanded(false);
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AnimatedBuilder(
          animation: Listenable.merge([_expandAnim, _idleController]),
          builder: (context, _) {
            final progress = _expandAnim.value;
            final showFan = progress > 0.01;
            final idleProgress =
                (_isExpanded || _hubHovered) ? 0.0 : _idleController.value;
            final idleScale =
                1.0 + (0.06 * math.sin(idleProgress * math.pi));

            final hubWidget = Semantics(
              button: true,
              label: _isExpanded
                  ? 'Collapse navigation menu'
                  : 'Explore sections',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (e) => _onHubPointerMove(e, hubWidth, hubHeight),
                onHover: (e) => _onHubPointerMove(e, hubWidth, hubHeight),
                onExit: _onHubPointerExit,
                child: GestureDetector(
                  key: BottomNavFan.hubKey,
                  behavior: HitTestBehavior.translucent,
                  onTap: _onHubTap,
                  child: Transform.scale(
                    scale: idleScale,
                    alignment: Alignment.bottomCenter,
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
                              color: Colors.white.withValues(alpha: 0.14),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _SemicircleHubPainter(
                          activeSection: widget.currentSection,
                          isExpanded: _isExpanded,
                          idleProgress: idleProgress,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

            // Keep the MouseRegion -> SizedBox -> Stack structure stable across
            // collapsed/expanded transitions while shrinking the collapsed
            // footprint strictly to the semicircle width so hovering outside
            // the semicircle never expands the menu.
            return MouseRegion(
              onExit: showFan ? _onExpandedAreaExit : null,
              child: SizedBox(
                width: showFan ? outerWidth : hubWidth,
                height: hubHeight + (72 * progress) + 6,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Expanded buttons: Top row (About me | Home icon | Career)
                    //                   Bottom row (Projects | [hub] | Articles)
                    if (showFan)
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
                                      const SizedBox(width: topGap),
                                      _NavHomeIconButton(
                                        key: BottomNavFan.homeIconKey,
                                        width: homeButtonWidth,
                                        height: 52,
                                        isActive: widget.currentSection ==
                                            SiteSection.home,
                                        onTap: () =>
                                            _handleNavigate(SiteSection.home),
                                      ),
                                      const SizedBox(width: topGap),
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

                    // Center semicircular 4-slice trigger hub
                    hubWidget,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Color _selectedDarkShade(Color base) => Color.lerp(base, Colors.black, 0.58)!;

class _NavHomeIconButton extends StatefulWidget {
  const _NavHomeIconButton({
    super.key,
    required this.width,
    required this.height,
    required this.isActive,
    required this.onTap,
  });

  final double width;
  final double height;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_NavHomeIconButton> createState() => _NavHomeIconButtonState();
}

class _NavHomeIconButtonState extends State<_NavHomeIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final baseFill = AppColors.surfaceElevated;
    final fillColor = widget.isActive
        ? _selectedDarkShade(baseFill)
        : (_hovered
            ? Color.lerp(baseFill, Colors.white, 0.12)!
            : baseFill);
    final borderColor = widget.isActive
        ? Color.lerp(AppColors.borderBright, Colors.black, 0.45)!
        : (_hovered
            ? Colors.white.withValues(alpha: 0.9)
            : AppColors.borderBright);

    return Semantics(
      button: true,
      label: 'Home',
      child: MouseRegion(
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
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: borderColor,
                width: widget.isActive ? 1.8 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
                if (_hovered && !widget.isActive)
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.16),
                    blurRadius: 12,
                  ),
              ],
            ),
            child: Icon(
              Icons.home_rounded,
              size: 23,
              color: widget.isActive
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
            ),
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

    final Color effectiveFill;
    final Color effectiveBorder;
    if (widget.isActive) {
      effectiveFill = _selectedDarkShade(fill);
      effectiveBorder = Color.lerp(border, Colors.black, 0.42)!;
    } else if (_hovered) {
      effectiveFill = Color.lerp(fill, border, 0.28)!;
      effectiveBorder = Colors.white.withValues(alpha: 0.85);
    } else {
      effectiveFill = fill;
      effectiveBorder = border;
    }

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
            color: effectiveFill,
            borderRadius: widget.borderRadius,
            border: Border.all(
              color: effectiveBorder,
              width: widget.isActive ? 1.8 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
              if (_hovered && !widget.isActive)
                BoxShadow(
                  color: border.withValues(alpha: 0.35),
                  blurRadius: 14,
                  spreadRadius: 0.5,
                ),
            ],
          ),
          child: StrokedText(
            widget.section.label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: widget.isActive
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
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
    required this.idleProgress,
  });

  final SiteSection activeSection;
  final bool isExpanded;
  final double idleProgress;

  /// Smooth left-to-right highlight envelope for each of the 4 slices during
  /// the 2-second idle prompt (`idleProgress` in 0..1).
  static double _sliceWaveBoost(int index, double t) {
    if (t <= 0.0 || t >= 1.0) return 0.0;
    const centers = [0.18, 0.39, 0.61, 0.82];
    const halfWidth = 0.24;
    final dist = (t - centers[index]).abs();
    if (dist >= halfWidth) return 0.0;
    return 0.5 * (1.0 + math.cos(math.pi * dist / halfWidth));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 2);
    final radius = math.min(size.width / 2 - 2, size.height - 4);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 4 wedges across the upper 180° arc (from π to 2π, left -> right):
    // 0. Projects (Red)   : π      -> 5π/4
    // 1. About me (Blue)  : 5π/4   -> 3π/2
    // 2. Career (Brown)   : 3π/2   -> 7π/4
    // 3. Articles (Green) : 7π/4   -> 2π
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
      final waveBoost = _sliceWaveBoost(i, idleProgress);

      // Selected slice drops into the same much darker shade as its nav button
      Color baseSliceColor = isSelected
          ? _selectedDarkShade(darkColor)
          : Color.lerp(darkColor, accentColor, isExpanded ? 0.22 : 0.10)!;

      if (waveBoost > 0.0) {
        final highlightTarget = Color.lerp(accentColor, Colors.white, 0.28)!;
        baseSliceColor = Color.lerp(
          baseSliceColor,
          highlightTarget,
          waveBoost * (isSelected ? 0.42 : 0.68),
        )!;
      }

      final fillPaint = Paint()
        ..color = baseSliceColor
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweep, true, fillPaint);

      final baseRim = isSelected
          ? Color.lerp(accentColor, Colors.black, 0.42)!
          : accentColor.withValues(alpha: 0.68);
      final rimColor = waveBoost > 0.0
          ? Color.lerp(baseRim, Colors.white, waveBoost * 0.65)!
          : baseRim;

      final arcBorderPaint = Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = waveBoost > 0.1 ? 2.2 : (isSelected ? 1.8 : 1.4);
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
        oldDelegate.isExpanded != isExpanded ||
        oldDelegate.idleProgress != idleProgress;
  }
}
