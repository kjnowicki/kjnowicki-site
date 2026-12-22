import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/site_models.dart';
import '../theme/app_theme.dart';

/// Renders the dark-grey-closer-to-black base background plus a large circular
/// radial soft-light gradient that transitions gracefully and slowly whenever
/// the user navigates between themed sections.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.section,
    required this.child,
  });

  final SiteSection section;
  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _colorController;

  Color _fromColor = Colors.transparent;
  Color _toColor = Colors.transparent;
  double _fromIntensity = 0.0;
  double _toIntensity = 0.0;

  @override
  void initState() {
    super.initState();
    _toColor = widget.section.glowColor;
    _fromColor = _toColor;
    _toIntensity = _intensityFor(widget.section);
    _fromIntensity = _toIntensity;

    _colorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
      value: 1.0,
    );
  }

  double _intensityFor(SiteSection section) {
    switch (section) {
      case SiteSection.home:
        return 0.0;
      case SiteSection.history:
        return 0.34;
      case SiteSection.about:
      case SiteSection.career:
      case SiteSection.projects:
      case SiteSection.articles:
        return 0.44;
    }
  }

  @override
  void didUpdateWidget(covariant AmbientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) {
      final curved = Curves.easeInOutCubic.transform(_colorController.value);
      _fromColor =
          Color.lerp(_fromColor, _toColor, curved) ?? _toColor;
      _fromIntensity =
          _fromIntensity + (_toIntensity - _fromIntensity) * curved;

      _toColor = widget.section.glowColor;
      _toIntensity = _intensityFor(widget.section);

      _colorController
        ..value = 0.0
        ..animateTo(1.0, curve: Curves.easeInOutCubic);
    }
  }

  @override
  void dispose() {
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorController,
      builder: (context, child) {
        final t = Curves.easeInOutCubic.transform(_colorController.value);
        final currentGlow =
            Color.lerp(_fromColor, _toColor, t) ?? Colors.transparent;
        final intensity = _fromIntensity + (_toIntensity - _fromIntensity) * t;

        // Graceful radial bloom expansion during section transitions
        final bloom = math.sin(t * math.pi);
        final radius = 0.92 + (bloom * 0.14);
        final centerY = -0.18 + (bloom * 0.06);

        return DecoratedBox(
          decoration: const BoxDecoration(color: AppColors.background),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Primary circular soft-light radial gradient
              if (intensity > 0.005)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.0, centerY),
                        radius: radius,
                        colors: [
                          currentGlow.withValues(alpha: intensity),
                          currentGlow.withValues(alpha: intensity * 0.45),
                          currentGlow.withValues(alpha: intensity * 0.12),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.36, 0.68, 1.0],
                      ),
                    ),
                  ),
                ),
              // Subtle secondary bottom horizon glow harmonizing with bottom nav
              if (intensity > 0.005)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.0, 1.05),
                        radius: 0.72,
                        colors: [
                          currentGlow.withValues(alpha: intensity * 0.35),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              ?child,
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}
