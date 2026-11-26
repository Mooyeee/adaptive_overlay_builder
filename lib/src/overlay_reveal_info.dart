import 'package:flutter/material.dart';

import 'overlay_alignment.dart';

/// Describes how an overlay is being revealed.
///
/// Passed to [AdaptiveOverlayBuilder.surfaceBuilder] so custom surfaces can
/// react to the resolved opening direction:
///
/// ```dart
/// surfaceBuilder: (context, child, reveal) => MySurface(
///   shadowOffset: reveal.direction * 6,
///   child: child,
/// ),
/// ```
@immutable
class OverlayRevealInfo {
  /// Creates the reveal description for a resolved [alignment].
  const OverlayRevealInfo(this.alignment);

  /// The alignment that was actually used, after automatic flipping.
  final OverlayAlignment alignment;

  /// The axis the overlay grows along.
  Axis get axis => alignment.axis;

  /// The edge of the overlay attached to the anchor.
  ///
  /// The reveal starts from this edge.
  Alignment get edge => alignment.revealAlignment;

  /// The direction the overlay grows towards, as a unit vector.
  Offset get direction {
    if (alignment.isVertical) {
      return Offset(0, alignment.isAbove ? -1 : 1);
    }

    return Offset(alignment.isLeft ? -1 : 1, 0);
  }

  /// Whether the overlay grows upwards.
  bool get growsUp => direction.dy < 0;

  /// Whether the overlay grows downwards.
  bool get growsDown => direction.dy > 0;

  /// Whether the overlay grows towards the left.
  bool get growsLeft => direction.dx < 0;

  /// Whether the overlay grows towards the right.
  bool get growsRight => direction.dx > 0;
}
