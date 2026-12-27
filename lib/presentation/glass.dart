import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A reusable "Liquid Glass" surface.
///
/// Renders its [child] on a frosted-glass panel: the content behind the panel
/// is blurred with a [BackdropFilter], overlaid with a subtle translucent
/// gradient, a hairline highlight border and a soft drop shadow. The tint,
/// border and shadow adapt automatically to the active theme brightness, so
/// the same panel works on light and dark backgrounds.
///
/// Place [GlassPanel] on top of any colorful or image-based background to get
/// the glass effect; on a flat background it degrades gracefully into a
/// subtle translucent card.
class GlassPanel extends StatelessWidget {
  /// Creates a glass surface wrapping [child].
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blurSigma = 22,
    this.enableShadow = true,
  });

  /// The content rendered on top of the glass surface.
  final Widget child;

  /// Corner radius of the panel, in logical pixels.
  final double borderRadius;

  /// Strength of the background blur, in sigma units.
  final double blurSigma;

  /// Whether to paint a soft drop shadow beneath the panel.
  final bool enableShadow;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    // Translucent tint layers: brighter at the top-left, fading towards the
    // bottom-right to mimic light refracting through glass.
    final Color tintTop;
    final Color tintBottom;
    final Color borderColor;
    final Color shadowColor;
    if (dark) {
      tintTop = const Color(0x2FFFFFFF);
      tintBottom = const Color(0x14FFFFFF);
      borderColor = const Color(0x38FFFFFF);
      shadowColor = const Color(0x66000000);
    } else {
      tintTop = const Color(0xC6FFFFFF);
      tintBottom = const Color(0x80FFFFFF);
      borderColor = const Color(0xB3FFFFFF);
      shadowColor = const Color(0x2E1E1B4B);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enableShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 28,
                  spreadRadius: -8,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[tintTop, tintBottom],
              ),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
