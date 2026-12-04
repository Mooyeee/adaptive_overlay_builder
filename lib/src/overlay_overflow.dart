import 'package:flutter/foundation.dart';

/// How an overlay behaves on one screen axis when its anchor moves near the
/// edges of the screen.
enum OverlayAxisBehavior {
  /// The overlay keeps following the anchor and may leave the screen.
  overflow,

  /// The overlay stops at the screen edge and stays inside the screen.
  clamp,
}

/// Per-axis overflow behavior for an anchored overlay.
///
/// By default the overlay follows its anchor on both axes, even when it leaves
/// the screen. Pass an [OverlayOverflowBehavior] to clamp one or both screen
/// axes to the edge:
///
/// ```dart
/// // Always keep the overlay inside the screen.
/// overflowBehavior: OverlayOverflowBehavior.clamp,
///
/// // Always follow the anchor, even outside the screen (the default).
/// overflowBehavior: OverlayOverflowBehavior.follow,
///
/// // Clamp horizontally, follow vertically.
/// overflowBehavior: const OverlayOverflowBehavior(
///   horizontal: OverlayAxisBehavior.clamp,
///   vertical: OverlayAxisBehavior.overflow,
/// ),
/// ```
///
/// When the overlay opens, the cross axis is clamped inside the screen while
/// the opening axis stays attached to the anchor and overflows if the content
/// does not fit on that side, so the overlay never covers its anchor.
///
/// A follow axis then keeps moving with the anchor by the same delta, so the
/// overlay can leave the screen while the anchor moves; a
/// [OverlayAxisBehavior.clamp] axis also stops at the screen edge while
/// following.
///
/// The axes are absolute: [horizontal] and [vertical] do not change when the
/// overlay flips its opening direction.
@immutable
class OverlayOverflowBehavior {
  /// Creates an overflow behavior with the given behavior per screen axis.
  const OverlayOverflowBehavior({
    required this.horizontal,
    required this.vertical,
  });

  /// Clamps both axes: the overlay never leaves the screen.
  static const OverlayOverflowBehavior clamp = OverlayOverflowBehavior(
    horizontal: OverlayAxisBehavior.clamp,
    vertical: OverlayAxisBehavior.clamp,
  );

  /// Overflows on both axes: the overlay keeps following the anchor and can
  /// leave the screen.
  static const OverlayOverflowBehavior follow = OverlayOverflowBehavior(
    horizontal: OverlayAxisBehavior.overflow,
    vertical: OverlayAxisBehavior.overflow,
  );

  /// The behavior of the horizontal screen axis.
  final OverlayAxisBehavior horizontal;

  /// The behavior of the vertical screen axis.
  final OverlayAxisBehavior vertical;

  /// Creates a copy with the given fields replaced.
  OverlayOverflowBehavior copyWith({
    OverlayAxisBehavior? horizontal,
    OverlayAxisBehavior? vertical,
  }) {
    return OverlayOverflowBehavior(
      horizontal: horizontal ?? this.horizontal,
      vertical: vertical ?? this.vertical,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OverlayOverflowBehavior &&
        other.horizontal == horizontal &&
        other.vertical == vertical;
  }

  @override
  int get hashCode => Object.hash(horizontal, vertical);

  @override
  String toString() =>
      'OverlayOverflowBehavior(horizontal: $horizontal, vertical: $vertical)';
}
