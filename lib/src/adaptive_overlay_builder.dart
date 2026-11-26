import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'overlay_alignment.dart';
import 'overlay_animated_section.dart';
import 'overlay_backdrop.dart';
import 'overlay_controller.dart';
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
  ///
  /// The child is automatically wrapped in a [CompositedTransformTarget].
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

  /// Whether to preserve the initially resolved alignment when the
  /// overlay content changes size.
  ///
  /// When true, the overlay maintains its initial opening direction
  /// even if its content grows or shrinks.
  ///
  /// When false, the alignment is recalculated whenever the
  /// content is measured.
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

class _AdaptiveOverlayBuilderState extends State<AdaptiveOverlayBuilder>
    with WidgetsBindingObserver {
  final _targetKey = GlobalKey();
  final _controller = OverlayController();
  final _entryKey = GlobalKey<_OverlayEntryContentState>();
  OverlayEntry? _entry;
  ScrollPosition? _scrollPosition;
  bool _closing = false;
  bool _rebuildScheduled = false;
  int _positionRevision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.bind(open, close);
  }

  @override
  void didChangeMetrics() {
    if (_entry == null) return;
    _positionRevision++;
    _scheduleOverlayRebuild();
  }

  @override
  void didUpdateWidget(covariant AdaptiveOverlayBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _positionRevision++;
    _scheduleOverlayRebuild();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = null;
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
    _controller
      ..unbind()
      ..dispose();
    super.dispose();
  }

  /// Marks the overlay content for a rebuild.
  void rebuildOverlay() => _entry?.markNeedsBuild();

  void _scheduleOverlayRebuild() {
    if (_rebuildScheduled || _entry == null) return;

    _rebuildScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;

      if (!mounted || _entry == null) return;
      rebuildOverlay();
    });
  }

  void _onScroll() {
    if (_entry == null) return;
    _positionRevision++;
    _scheduleOverlayRebuild();
  }

  /// Inserts the overlay entry and starts the opening animation.
  void open() {
    if (_entry != null) {
      if (_closing) {
        _closing = false;
        _entryKey.currentState?.reopen();
      }

      return;
    }

    final overlay = Overlay.of(context, rootOverlay: widget.useRootOverlay);
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    _closing = false;
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = Scrollable.maybeOf(context)?.position;
    _scrollPosition?.addListener(_onScroll);
    _entry = OverlayEntry(
      builder: (entryContext) => themes.wrap(
        _OverlayEntryContent(
          key: _entryKey,
          owner: this,
          overlaySize:
              (overlay.context.findRenderObject() as RenderBox?)?.size ??
                  Size.zero,
        ),
      ),
    );
    overlay.insert(_entry!);
    _controller.setOpen(true);
  }

  /// Starts the overlay's closing animation.
  void close() {
    if (_entry == null || _closing) return;
    _closing = true;
    _entryKey.currentState?.dismiss();
  }

  void _remove() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = null;
    final entry = _entry;
    _entry = null;
    _closing = false;
    entry?.remove();
    entry?.dispose();
    _controller.setOpen(false);
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(
        key: _targetKey,
        child: widget.child(_controller),
      );
}

class _OverlayEntryContent extends StatefulWidget {
  const _OverlayEntryContent({
    super.key,
    required this.owner,
    required this.overlaySize,
  });

  final _AdaptiveOverlayBuilderState owner;
  final Size overlaySize;

  @override
  State<_OverlayEntryContent> createState() => _OverlayEntryContentState();
}

class _OverlayEntryContentState extends State<_OverlayEntryContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _backdrop = AnimationController(
    vsync: this,
    duration: widget.owner.widget.animationDuration,
  );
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

  @override
  Widget build(BuildContext context) {
    final config = widget.owner.widget;
    final owner = widget.owner;
    // The overlay can be resized (window resize, display change). Read its
    // current size during build so positioning and clamping use fresh bounds;
    // the size captured when the entry was inserted is only a fallback.
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final overlaySize = overlayBox != null && overlayBox.hasSize
        ? overlayBox.size
        : widget.overlaySize;

    return PhysicalModel(
      color: Color(0x00000000),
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
          OverlayPositioner(
            targetKey: owner._targetKey,
            overlaySize: overlaySize,
            positionRevision: owner._positionRevision,
            alignment: config.alignment,
            anchorMode: config.anchorMode,
            offset: config.offset,
            screenPadding: config.screenPadding,
            maintainAlignment: config.maintainAlignment,
            contentBuilder: (context, position) =>
                config.overlay(context, owner._controller, position),
            transitionBuilder: (context, position, child) {
              if (!_ready) _onReady();
              return OverlayAnimatedSection(
                expand: _expanded,
                reveal: OverlayRevealInfo(position.alignment),
                duration: config.animationDuration,
                curve: config.animationCurve,
                animationDismissed: owner._remove,
                surfaceBuilder: config.surfaceBuilder ??
                    (context, child, reveal) => OverlaySurface(
                          reveal: reveal,
                          shadowColor: config.shadowColor,
                          child: child,
                        ),
                child: child,
              );
            },
          ),
        ],
      ),
    );
  }
}
