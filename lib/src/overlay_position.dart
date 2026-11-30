import 'package:flutter/widgets.dart';

import 'overlay_alignment.dart';

/// The resolved geometry of an overlay after it has been measured.
///
/// The builder measures its content on the first frame and passes the
/// resulting position to the `overlay` callback. Until then, the position is
/// `null`.
///
/// Use [availableHeight] or [availableWidth] to size scrollable content, and
/// [targetCenterX]/[targetCenterY] to draw arrows or carets that point at the
/// anchor.
@immutable
class OverlayPosition {
  /// Creates an immutable description of the resolved overlay geometry.
  const OverlayPosition({
    required this.alignment,
    required this.targetAnchor,
    required this.followerAnchor,
    required this.offset,
    required this.availableHeight,
    required this.size,
    required this.targetCenterX,
    required this.targetCenterY,
    required this.availableWidth,
  });

  /// The alignment that was actually used.
  ///
  /// This is the preferred alignment when the overlay fits on that side,
  /// or its flipped version when it does not.
  final OverlayAlignment alignment;

  /// The point on the anchor the overlay is attached to.
  final Alignment targetAnchor;

  /// The point on the overlay that is attached to the anchor.
  final Alignment followerAnchor;

  /// The offset applied on top of the anchor positioning.
  final Offset offset;

  /// The height available to the overlay in its opening direction.
  final double availableHeight;

  /// The measured (unscaled) size of the overlay content.
  final Size size;

  /// The width available to the overlay in its opening direction.
  final double availableWidth;

  /// Horizontal center of the anchor, in coordinates local to the content.
  final double targetCenterX;

  /// Vertical center of the anchor, in coordinates local to the content.
  final double targetCenterY;

  /// Whether the overlay is displayed above its anchor.
  bool get isAbove => alignment.isAbove;

  /// The alignment used by the reveal animation.
  Alignment get animationAlignment => alignment.revealAlignment;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OverlayPosition &&
        other.alignment == alignment &&
        other.targetAnchor == targetAnchor &&
        other.followerAnchor == followerAnchor &&
        other.offset == offset &&
        other.availableHeight == availableHeight &&
        other.size == size &&
        other.targetCenterX == targetCenterX &&
        other.targetCenterY == targetCenterY &&
        other.availableWidth == availableWidth;
  }

  @override
  int get hashCode => Object.hash(
        alignment,
        targetAnchor,
        followerAnchor,
        offset,
        availableHeight,
        size,
        targetCenterX,
        targetCenterY,
        availableWidth,
      );
}
