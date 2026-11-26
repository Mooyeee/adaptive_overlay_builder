import 'package:flutter/material.dart';

import 'overlay_reveal_info.dart';

/// The Material surface drawn behind overlay content.
///
/// [AdaptiveOverlayBuilder] renders the surface outside the reveal clip, so
/// its shape, elevation and shadow follow the animated size of the overlay
/// instead of being cut off.
///
/// When [reveal] is provided, the shadow is offset in the direction the
/// overlay grows: a card revealing downwards casts a shadow that is more
/// prominent below it, a card revealing to the right casts it on the right,
/// and so on.
///
/// The surface is transparent by default: set [color] or give the content its
/// own background. Customize it through `AdaptiveOverlayBuilder.surfaceBuilder`:
///
/// ```dart
/// surfaceBuilder: (context, child, reveal) => OverlaySurface(
///   reveal: reveal,
///   elevation: 12,
///   color: Theme.of(context).colorScheme.surfaceContainerHigh,
///   shape: const RoundedRectangleBorder(
///     borderRadius: BorderRadius.all(Radius.circular(20)),
///   ),
///   child: child,
/// ),
/// ```
class OverlaySurface extends StatelessWidget {
  /// Creates a surface for overlay content.
  const OverlaySurface({
    super.key,
    required this.child,
    this.reveal,
    this.elevation = 4,
    this.color,
    this.shape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    this.clipBehavior = Clip.antiAlias,
  });

  /// The content displayed inside the surface.
  final Widget child;

  /// The reveal metadata received by `surfaceBuilder`.
  ///
  /// When provided, the surface uses a directional shadow: the shadow is
  /// offset towards the side the overlay grows towards. When null, the
  /// standard Material elevation shadow is used.
  final OverlayRevealInfo? reveal;

  /// The elevation, and therefore the intensity of the shadow.
  ///
  /// Defaults to 4.
  final double elevation;

  /// The background color of the surface.
  ///
  /// Defaults to transparent, so the content is responsible for its own
  /// background unless a color is provided.
  final Color? color;

  /// The shape of the surface and of its shadow.
  ///
  /// Defaults to a rounded rectangle with a 0 pixel radius.
  final ShapeBorder shape;

  /// How the content is clipped to [shape].
  ///
  /// Defaults to [Clip.antiAlias].
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final reveal = this.reveal;

    final surface = Material(
      elevation: reveal == null ? elevation : 0,
      color: color ?? Colors.transparent,
      shape: shape,
      clipBehavior: clipBehavior,
      child: child,
    );

    if (reveal == null || elevation <= 0) return surface;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _OverlayShadowPainter(
                shape: shape,
                direction: reveal.direction,
                elevation: elevation,
                color: Theme.of(context).shadowColor,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        ),
        surface,
      ],
    );
  }
}

class _OverlayShadowPainter extends CustomPainter {
  const _OverlayShadowPainter({
    required this.shape,
    required this.direction,
    required this.elevation,
    required this.color,
    required this.textDirection,
  });

  final ShapeBorder shape;
  final Offset direction;
  final double elevation;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (debugDisableShadows || elevation <= 0 || size.isEmpty) return;

    final path = shape.getOuterPath(
      Offset.zero & size,
      textDirection: textDirection,
    );

    // Ambient shadow, centered.
    final ambientAlpha = (0.05 + elevation * 0.004).clamp(0.0, 0.12);
    final blurSigma = 1.5 + elevation * 1.1;
    final ambient = Paint()
      ..color = color.withAlpha((ambientAlpha * 255).round())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma * 1.15);
    canvas.drawPath(path, ambient);

    // Key shadow, offset towards the side the overlay is growing towards.
    final keyAlpha = (0.09 + elevation * 0.009).clamp(0.0, 0.24);
    final offset = 0.5 + elevation * 0.8;
    final key = Paint()
      ..color = color.withAlpha((keyAlpha * 255).round())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);

    canvas
      ..save()
      ..translate(direction.dx * offset, direction.dy * offset)
      ..drawPath(path, key)
      ..restore();
  }

  @override
  bool shouldRepaint(_OverlayShadowPainter oldDelegate) {
    return shape != oldDelegate.shape ||
        direction != oldDelegate.direction ||
        elevation != oldDelegate.elevation ||
        color != oldDelegate.color ||
        textDirection != oldDelegate.textDirection;
  }
}
