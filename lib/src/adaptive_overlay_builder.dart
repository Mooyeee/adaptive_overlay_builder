import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'overlay_alignment.dart';
import 'overlay_animated_section.dart';
import 'overlay_backdrop.dart';
import 'overlay_controller.dart';
import 'overlay_overflow.dart';
import 'overlay_position.dart';
import 'overlay_positioner.dart';
import 'overlay_reveal_info.dart';
import 'overlay_surface.dart';

/// Builds an adaptive overlay anchored to a widget.
///
/// Automatically measures and positions the overlay within the
/// available space, flipping its opening direction when necessary
/// and adjusting its position to avoid overflowing the boundaries.
///
/// Supports vertical and horizontal placement, configurable
/// anchor overlap, animated transitions, and an optional backdrop.
///
/// The overlay content is wrapped in a [OverlaySurface] by default. The
/// surface is drawn outside the reveal clip, so its shadow follows the
/// animated size of the overlay and is never cut off.
///
/// The overlay's lifecycle, positioning, and animations are managed
/// internally through an [OverlayController].
///
/// Example:
/// ```dart
/// AdaptiveOverlayBuilder(
///   alignment: OverlayAlignment.bottomStart,
///   anchorMode: OverlayAnchorMode.overlap,
///   child: (controller) => IconButton(
///     onPressed: controller.toggle,
///     icon: const Icon(Icons.arrow_drop_down),
///   ),
///   overlay: (context, controller, position) => ListTile(
///     title: const Text('Option'),
///     onTap: controller.close,
///   ),
/// )
/// ```
class AdaptiveOverlayBuilder extends StatefulWidget {
  /// Creates an overlay anchored to the widget built by [child].
  const AdaptiveOverlayBuilder({
    super.key,
    required this.child,
    required this.overlay,
    this.surfaceBuilder,
    this.alignment = OverlayAlignment.bottomStart,
    this.anchorMode = OverlayAnchorMode.adjacent,
    this.overflowBehavior = OverlayOverflowBehavior.follow,
    this.offset = Offset.zero,
    this.screenPadding = 8,
    this.backdropFilter,
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationCurve = Curves.linearToEaseOut,
    this.dismissOnOutsideTap = true,
    this.blockOuterInteractions = false,
    this.useRootOverlay = true,
    this.maintainAlignment = true,
    this.shadowColor,
  });

  /// Builds the widget used as the overlay's anchor.
  ///
  /// The provided [OverlayController] can be used to open, close,
  /// or toggle the overlay.
  final Widget Function(OverlayController controller) child;

  /// Builds the content displayed inside the overlay.
  ///
  /// The provided [OverlayController] can be used to control the overlay.
  ///
  /// [OverlayPosition] is null during the initial measurement pass.
  /// Once measured, it contains the resolved alignment, available space,
  /// and positioning information.
  ///
  /// The content is automatically positioned and animated.
  ///
  /// Return plain content (padding, columns, lists): the surface wraps it
  /// with background, shape, clipping and elevation. Do not add another
  /// elevated surface inside, or its shadow would be clipped by the reveal
  /// animation. Use [surfaceBuilder] to customize the surface.
  ///
  /// The package has no Material dependency: wrap Material content in a
  /// transparent `Material` inside this builder.
  final Widget Function(
    BuildContext context,
    OverlayController controller,
    OverlayPosition? position,
  ) overlay;

  /// Builds the surface that wraps the overlay content.
  ///
  /// The surface is rendered outside the reveal clip, so its shape, elevation
  /// and shadow follow the animated size of the overlay instead of being cut
  /// off. It receives the animated content as `child` and must size itself to
  /// it.
  ///
  /// [OverlayRevealInfo] describes the resolved reveal: the alignment after
  /// automatic flipping, the growth [OverlayRevealInfo.direction], the
  /// attached [OverlayRevealInfo.edge], and helpers such as
  /// [OverlayRevealInfo.growsDown].
  ///
  /// Do not add padding around the child in the surface: the overlay is
  /// measured from the content, so put padding inside the content instead.
  ///
  /// When null, a default [OverlaySurface] is used.
  ///
  /// Return `child` unchanged to draw no surface at all. In that case any
  /// shadow painted by the content is clipped by the reveal animation.
  final Widget Function(
    BuildContext context,
    Widget child,
    OverlayRevealInfo reveal,
  )? surfaceBuilder;

  /// The preferred alignment of the overlay relative to its anchor.
  ///
  /// The actual alignment may be flipped automatically when there is
  /// insufficient space in the preferred direction.
  ///
  /// Defaults to [OverlayAlignment.bottomStart].
  final OverlayAlignment alignment;

  /// Determines whether the overlay is positioned adjacent to or
  /// overlapping its anchor.
  ///
  /// Defaults to [OverlayAnchorMode.adjacent].
  final OverlayAnchorMode anchorMode;

  /// How the overlay behaves on each screen axis when the anchor approaches
  /// the edges of the screen.
  ///
  /// Defaults to [OverlayOverflowBehavior.follow]: when the overlay opens the
  /// cross axis is clamped inside the screen while the opening axis stays
  /// attached to the anchor and overflows if the content does not fit on that
  /// side, so the overlay never covers its anchor. It then keeps following the
  /// anchor on both axes and may leave the screen.
  ///
  /// Pass [OverlayOverflowBehavior.clamp] to also keep the overlay inside the
  /// screen while following, or a custom [OverlayOverflowBehavior] to
  /// configure the two screen axes independently (for example clamp
  /// horizontally and follow vertically).
  final OverlayOverflowBehavior overflowBehavior;

  /// Additional offset applied to the overlay's position.
  ///
  /// Defaults to [Offset.zero].
  final Offset offset;

  /// Minimum distance maintained between the overlay and the
  /// boundaries of the available overlay area.
  ///
  /// Defaults to 8 logical pixels.
  final double screenPadding;

  /// Duration of the overlay's opening and closing animations.
  ///
  /// Defaults to 250 milliseconds.
  final Duration animationDuration;

  /// Curve used for the overlay's opening and closing animations.
  ///
  /// Defaults to [Curves.linearToEaseOut].
  final Curve animationCurve;

  /// Optional filter applied to the content behind the overlay.
  ///
  /// The filter is applied to the backdrop, not to the overlay content.
  ///
  /// When null, no backdrop filter is applied.
  final ImageFilter Function(double progress)? backdropFilter;

  /// Whether tapping outside the overlay dismisses it.
  ///
  /// Defaults to true.
  final bool dismissOnOutsideTap;

  /// Whether the overlay backdrop intercepts pointer interactions
  /// with the widgets underneath it.
  ///
  /// Defaults to false, so the page behind the overlay can still be scrolled
  /// and receive gestures. Set it to true to make the overlay modal.
  final bool blockOuterInteractions;

  /// Whether to insert the overlay into the root [Overlay].
  ///
  /// When false, the nearest ancestor [Overlay] is used instead.
  ///
  /// Defaults to true.
  final bool useRootOverlay;

  /// Whether to preserve the initially resolved alignment.
  ///
  /// When true, the overlay maintains its initial opening direction,
  /// even if its content grows or shrinks or the anchor moves.
  ///
  /// When false, the alignment is recalculated on every layout: the overlay
  /// flips dynamically while the anchor moves (for example while scrolling)
  /// and flips back when the preferred side has room again.
  ///
  /// Defaults to true.
  final bool maintainAlignment;

  /// The color of the directional shadow when the overlay is revealed.
  ///
  /// Defaults to black.
  final Color? shadowColor;

  @override
  State<AdaptiveOverlayBuilder> createState() => _AdaptiveOverlayBuilderState();
}

class _AdaptiveOverlayBuilderState extends State<AdaptiveOverlayBuilder> {
  final _targetKey = GlobalKey();
  final _controller = OverlayController();
  final _portal = OverlayPortalController();
  final _contentKey = GlobalKey<_OverlayContentState>();
  bool _open = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller.bind(open, close);
  }

  @override
  void dispose() {
    _controller
      ..unbind()
      ..dispose();
    super.dispose();
  }

  /// Shows the overlay and starts the opening animation.
  void open() {
    if (_open) {
      if (_closing) {
        _closing = false;
        _contentKey.currentState?.reopen();
      }

      return;
    }

    _open = true;
    _closing = false;
    _portal.show();
    _controller.setOpen(true);
  }

  /// Starts the overlay's closing animation.
  void close() {
    if (!_open || _closing) return;
    _closing = true;

    final content = _contentKey.currentState;
    if (content == null) {
      // Closed before the overlay child was mounted.
      _remove();
      return;
    }

    content.dismiss();
  }

  void _remove() {
    if (!_open) return;
    _open = false;
    _closing = false;
    _portal.hide();
    _controller.setOpen(false);
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(
      key: _targetKey,
      child: widget.child(_controller),
    );

    Widget overlayChild(BuildContext context) => _OverlayContent(
          key: _contentKey,
          owner: this,
        );

    if (widget.useRootOverlay) {
      // `targetsRootOverlay` is deprecated after Flutter 3.33, but it is the
      // only way to target the root overlay when supporting Flutter 3.27.
      // ignore: deprecated_member_use
      return OverlayPortal.targetsRootOverlay(
        controller: _portal,
        overlayChildBuilder: overlayChild,
        child: child,
      );
    }

    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: overlayChild,
      child: child,
    );
  }
}

class _OverlayContent extends StatefulWidget {
  const _OverlayContent({
    super.key,
    required this.owner,
  });

  final _AdaptiveOverlayBuilderState owner;

  @override
  State<_OverlayContent> createState() => _OverlayContentState();
}

class _OverlayContentState extends State<_OverlayContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _backdrop = AnimationController(
    vsync: this,
    duration: widget.owner.widget.animationDuration,
  );
  final _contentKey = GlobalKey();
  OverlayPosition? _position;
  bool _expanded = false;
  bool _ready = false;

  @override
  void dispose() {
    _backdrop.dispose();
    super.dispose();
  }

  void dismiss() {
    if (!mounted) return;
    setState(() => _expanded = false);
    _backdrop.reverse();
    if (!_ready) widget.owner._remove();
  }

  void reopen() {
    if (!mounted) return;
    if (_ready) {
      setState(() => _expanded = true);
      _backdrop.forward();
    }
  }

  void _onReady() {
    if (_ready) return;
    // The positioner has already laid out the child and resolved its position.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.owner._closing) return;
      setState(() {
        _ready = true;
        _expanded = true;
      });
      _backdrop.forward();
    });
  }

  void _onPositionResolved(OverlayPosition position) {
    if (!mounted || position == _position) return;
    setState(() => _position = position);
  }

  Widget _buildContent(BuildContext context) {
    final config = widget.owner.widget;
    return KeyedSubtree(
      key: _contentKey,
      child: config.overlay(context, widget.owner._controller, _position),
    );
  }

  Widget _buildTransition(
    BuildContext context,
    OverlayPosition position,
    Widget child,
  ) {
    final config = widget.owner.widget;
    if (!_ready) _onReady();
    return OverlayAnimatedSection(
      expand: _expanded,
      reveal: OverlayRevealInfo(position.alignment),
      duration: config.animationDuration,
      curve: config.animationCurve,
      animationDismissed: widget.owner._remove,
      surfaceBuilder: config.surfaceBuilder ??
          (context, child, reveal) => OverlaySurface(
                reveal: reveal,
                shadowColor: config.shadowColor,
                child: child,
              ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.owner.widget;
    final owner = widget.owner;
    final position = _position;

    var content = _buildContent(context);
    content = IgnorePointer(
      ignoring: position == null,
      child: Opacity(
        opacity: position == null ? 0 : 1,
        child: content,
      ),
    );
    if (position != null) {
      content = _buildTransition(context, position, content);
    }

    return PhysicalModel(
      color: const Color(0x00000000),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _backdrop,
              builder: (context, _) => OverlayBackdrop(
                progress: _backdrop.value,
                filter: config.backdropFilter,
                blockInteractions: config.blockOuterInteractions,
                onTap: config.dismissOnOutsideTap ? owner.close : null,
              ),
            ),
          ),
          Positioned.fill(
            child: OverlayPositioner(
              anchorKey: owner._targetKey,
              contentKey: _contentKey,
              alignment: config.alignment,
              anchorMode: config.anchorMode,
              overflowBehavior: config.overflowBehavior,
              offset: config.offset,
              screenPadding: config.screenPadding,
              maintainAlignment: config.maintainAlignment,
              onPositionResolved: _onPositionResolved,
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}
