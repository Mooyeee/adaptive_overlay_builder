import 'package:flutter/material.dart';

/// Where an overlay is placed relative to its anchor.
///
/// The alignment describes the preferred direction. [AdaptiveOverlayBuilder]
/// flips it automatically when the overlay does not fit on that side.
///
/// Vertical alignments (`top*` and `bottom*`) open above or below the anchor;
/// horizontal alignments (`left*` and `right*`) open beside it.
enum OverlayAlignment {
  /// Above the anchor, aligned to its start edge.
  topStart,

  /// Above the anchor, centered horizontally.
  topCenter,

  /// Above the anchor, aligned to its end edge.
  topEnd,

  /// Below the anchor, aligned to its start edge.
  bottomStart,

  /// Below the anchor, centered horizontally.
  bottomCenter,

  /// Below the anchor, aligned to its end edge.
  bottomEnd,

  /// To the left of the anchor, aligned to its top edge.
  leftTop,

  /// To the left of the anchor, centered vertically.
  leftCenter,

  /// To the left of the anchor, aligned to its bottom edge.
  leftBottom,

  /// To the right of the anchor, aligned to its top edge.
  rightTop,

  /// To the right of the anchor, centered vertically.
  rightCenter,

  /// To the right of the anchor, aligned to its bottom edge.
  rightBottom;

  /// The axis the overlay grows along.
  Axis get axis => switch (this) {
        topStart ||
        topCenter ||
        topEnd ||
        bottomStart ||
        bottomCenter ||
        bottomEnd =>
          Axis.vertical,
        _ => Axis.horizontal,
      };

  /// Whether the overlay opens above or below its anchor.
  bool get isVertical => axis == Axis.vertical;

  /// Whether the overlay opens above its anchor.
  bool get isAbove => switch (this) {
        topStart || topCenter || topEnd => true,
        _ => false,
      };

  /// Whether the overlay opens to the left of its anchor.
  bool get isLeft => switch (this) {
        leftTop || leftCenter || leftBottom => true,
        _ => false,
      };

  /// The alignment on the opposite side of the anchor.
  ///
  /// Used when the overlay does not fit in the preferred direction.
  OverlayAlignment get flipped => switch (this) {
        topStart => bottomStart,
        topCenter => bottomCenter,
        topEnd => bottomEnd,
        bottomStart => topStart,
        bottomCenter => topCenter,
        bottomEnd => topEnd,
        leftTop => rightTop,
        leftCenter => rightCenter,
        leftBottom => rightBottom,
        rightTop => leftTop,
        rightCenter => leftCenter,
        rightBottom => leftBottom,
      };

  /// The point on the anchor the overlay is attached to.
  ///
  /// [direction] resolves the start/end variants, and [anchorMode] decides
  /// whether the overlay attaches to the anchor's outer edge or overlaps it.
  Alignment targetAnchor(
    TextDirection direction,
    OverlayAnchorMode anchorMode,
  ) {
    if (isVertical) {
      final horizontal = switch (this) {
        topStart || bottomStart => AlignmentDirectional.centerStart,
        topEnd || bottomEnd => AlignmentDirectional.centerEnd,
        _ => AlignmentDirectional.center,
      };

      final x = horizontal.resolve(direction).x;

      final y = switch (anchorMode) {
        OverlayAnchorMode.adjacent => isAbove ? -1.0 : 1.0,
        OverlayAnchorMode.overlap => isAbove ? 1.0 : -1.0,
      };

      return Alignment(x, y);
    }

    final y = switch (this) {
      leftTop || rightTop => -1.0,
      leftBottom || rightBottom => 1.0,
      _ => 0.0,
    };

    final x = switch (anchorMode) {
      OverlayAnchorMode.adjacent => isLeft ? -1.0 : 1.0,
      OverlayAnchorMode.overlap => isLeft ? 1.0 : -1.0,
    };

    return Alignment(x, y);
  }

  /// The point on the overlay that is attached to the anchor.
  ///
  /// [direction] resolves the start/end variants.
  Alignment followerAnchor(TextDirection direction) {
    if (isVertical) {
      final horizontal = switch (this) {
        topStart || bottomStart => AlignmentDirectional.centerStart,
        topEnd || bottomEnd => AlignmentDirectional.centerEnd,
        _ => AlignmentDirectional.center,
      };

      final x = horizontal.resolve(direction).x;

      return Alignment(x, isAbove ? 1.0 : -1.0);
    }

    final y = switch (this) {
      leftTop || rightTop => -1.0,
      leftBottom || rightBottom => 1.0,
      _ => 0.0,
    };

    return Alignment(isLeft ? 1.0 : -1.0, y);
  }

  /// The edge of the overlay attached to the anchor.
  ///
  /// Used as the origin of the reveal animation, so the content appears to
  /// grow out of the anchor edge it is attached to.
  Alignment get revealAlignment {
    if (isVertical) {
      return isAbove ? Alignment.bottomCenter : Alignment.topCenter;
    }

    return isLeft ? Alignment.centerRight : Alignment.centerLeft;
  }
}

/// Whether an overlay sits next to its anchor or overlaps it.
enum OverlayAnchorMode {
  /// The overlay starts at the anchor's outer edge, outside the anchor.
  adjacent,

  /// The overlay overlaps the anchor, growing from the anchor's far edge.
  overlap,
}
