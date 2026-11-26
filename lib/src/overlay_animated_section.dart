import 'package:flutter/material.dart';

import 'overlay_reveal_info.dart';

/// Reveals its child progressively along the reveal axis.
///
/// The content is clipped inside the [surfaceBuilder] surface, while the
/// surface itself sits outside the clip. The shadow therefore follows the
/// growing overlay and is never cut off.
class OverlayAnimatedSection extends StatefulWidget {
  /// Creates an animated reveal section.
  const OverlayAnimatedSection({
    super.key,
    required this.expand,
    required this.child,
    required this.reveal,
    required this.animationDismissed,
    required this.surfaceBuilder,
    this.onExpandAnimationEnded,
    this.duration = const Duration(milliseconds: 250),
    this.curve = Curves.linearToEaseOut,
  });

  /// Whether the child is expanded or collapsed.
  final bool expand;

  /// The content revealed by the animation.
  final Widget child;

  /// The resolved reveal information.
  final OverlayRevealInfo reveal;

  /// Builds the surface around the clipped content.
  ///
  /// The surface receives the animated content as its child and must size
  /// itself to it. It is rendered outside the reveal clip so shadows and
  /// elevation are not clipped. [OverlayRevealInfo] is passed through so
  /// custom surfaces can react to the reveal direction.
  final Widget Function(
    BuildContext context,
    Widget child,
    OverlayRevealInfo reveal,
  ) surfaceBuilder;

  /// Called when the collapse animation finishes.
  final VoidCallback animationDismissed;

  /// Called when the expand animation finishes.
  final VoidCallback? onExpandAnimationEnded;

  /// Duration of the reveal and dismiss animations.
  final Duration duration;

  /// Curve of the reveal and dismiss animations.
  final Curve curve;

  @override
  State<OverlayAnimatedSection> createState() => _OverlayAnimatedSectionState();
}

class _OverlayAnimatedSectionState extends State<OverlayAnimatedSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_onStatus);

  late CurvedAnimation _animation = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  @override
  void initState() {
    super.initState();
    if (widget.expand) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant OverlayAnimatedSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }

    if (widget.curve != oldWidget.curve) {
      final previousAnimation = _animation;
      _animation = CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      );
      previousAnimation.dispose();
    }

    if (widget.expand != oldWidget.expand) {
      if (widget.expand) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onExpandAnimationEnded?.call();
    } else if (status == AnimationStatus.dismissed) {
      widget.animationDismissed();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The SizeTransition clips the content (the reveal). The surface wraps
    // it from the outside, so the surface's shadow grows with the content
    // instead of being clipped together with it.
    final surface = widget.surfaceBuilder(
      context,
      SizeTransition(
        axis: widget.reveal.axis,
        sizeFactor: _animation,
        alignment: widget.reveal.edge,
        fixedCrossAxisSizeFactor: 1,
        child: widget.child,
      ),
      widget.reveal,
    );

    return FadeTransition(opacity: _animation, child: surface);
  }
}
