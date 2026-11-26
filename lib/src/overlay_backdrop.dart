import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Full-screen layer drawn behind an overlay.
///
/// It optionally blurs the content behind the overlay and captures taps
/// outside of the overlay content.
class OverlayBackdrop extends StatelessWidget {
  /// Creates the backdrop layer.
  const OverlayBackdrop({
    super.key,
    required this.progress,
    required this.onTap,
    this.filter,
    this.blockInteractions = false,
  });

  /// The opening animation progress, from 0 to 1.
  ///
  /// Passed to [filter] so the backdrop effect can animate in.
  final double progress;

  /// Called when the backdrop is tapped.
  final VoidCallback? onTap;

  /// Whether the backdrop absorbs pointer events.
  ///
  /// When false, taps still reach [onTap], but widgets underneath can also
  /// receive gestures and scroll.
  final bool blockInteractions;

  /// Builds the image filter applied behind the overlay.
  ///
  /// Receives the current animation [progress].
  final ImageFilter Function(double progress)? filter;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: blockInteractions
          ? HitTestBehavior.opaque
          : HitTestBehavior.translucent,
      onTap: onTap,
      child: ClipRect(
        child: filter != null
            ? BackdropFilter(
                filter: filter!.call(progress),
                child: const SizedBox.expand(),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}
