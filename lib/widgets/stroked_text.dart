import 'package:flutter/material.dart';

/// Renders white text with a crisp 2px black stroke, used on colorful elements
/// per the site's visual theme specification.
class StrokedText extends StatelessWidget {
  const StrokedText(
    this.text, {
    super.key,
    this.style,
    this.strokeColor = Colors.black,
    this.strokeWidth = 2.0,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final Color strokeColor;
  final double strokeWidth;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? const TextStyle()).copyWith(
      color: Colors.white,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: IgnorePointer(
            child: Text(
              text,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
              style: effectiveStyle.copyWith(
                color: null,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = strokeWidth * 2
                  ..strokeJoin = StrokeJoin.round
                  ..color = strokeColor,
              ),
            ),
          ),
        ),
        Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          style: effectiveStyle,
        ),
      ],
    );
  }
}
