import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'overlay_alignment.dart';
import 'overlay_position.dart';

/// Measures the *unanimated* child and resolves its final anchored placement.
///
/// Coordinates are local to the overlay, not necessarily the physical screen.
class OverlayPositioner extends StatefulWidget {
  /// Creates the widget that measures and positions the overlay content.
  const OverlayPositioner({
    super.key,
    required this.targetKey,
    required this.overlaySize,
    required this.contentBuilder,
    required this.transitionBuilder,
    this.positionRevision = 0,
    this.alignment = OverlayAlignment.bottomStart,
    this.anchorMode = OverlayAnchorMode.adjacent,
    this.offset = Offset.zero,
    this.screenPadding = 8,
    this.maintainAlignment = true,
  });

  /// The key of the anchor used to read its on-screen rectangle.
  final GlobalKey targetKey;

  /// The size of the overlay the content is inserted into.
  final Size overlaySize;

  /// A counter that changes when the anchor may have moved.
  final int positionRevision;

  /// Builds the overlay content.
  ///
  /// The position is null during the first measurement pass.
  final Widget Function(BuildContext context, OverlayPosition? position)
      contentBuilder;

  /// Wraps the measured content in its animated transition.
  final Widget Function(
    BuildContext context,
    OverlayPosition position,
    Widget child,
  ) transitionBuilder;

  /// The preferred alignment of the overlay relative to its anchor.
  final OverlayAlignment alignment;

  /// Whether the overlay sits next to or overlaps its anchor.
  final OverlayAnchorMode anchorMode;

  /// Additional offset applied to the overlay's position.
  final Offset offset;

  /// Minimum distance kept between the overlay and the screen edges.
  final double screenPadding;

  /// Whether the initially resolved alignment is kept when the content
  /// changes size.
  final bool maintainAlignment;

  @override
  State<OverlayPositioner> createState() => _OverlayPositionerState();
}

class _OverlayPositionerState extends State<OverlayPositioner> {
  final _contentKey = GlobalKey();
  OverlayPosition? _position;
  bool _scheduled = false;
  bool _forceAlignmentEvaluation = false;
  double? _left;
  double? _top;
  double? _right;
  double? _bottom;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant OverlayPositioner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.alignment != oldWidget.alignment) {
      // A changed preferred side must win over maintainAlignment.
      _forceAlignmentEvaluation = true;
    }
    if (widget.overlaySize != oldWidget.overlaySize ||
        widget.positionRevision != oldWidget.positionRevision ||
        widget.alignment != oldWidget.alignment ||
        widget.offset != oldWidget.offset ||
        widget.anchorMode != oldWidget.anchorMode ||
        widget.maintainAlignment != oldWidget.maintainAlignment) {
      _schedule();
    }
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _measure();
    });
  }

  void _measure() {
    final content =
        _contentKey.currentContext?.findRenderObject() as RenderBox?;
    final target =
        widget.targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (content == null ||
        target == null ||
        !content.hasSize ||
        !target.hasSize) {
      return;
    }
    final overlay =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (overlay == null || !overlay.hasSize) return;
    final overlaySize = overlay.size;
    final targetTopLeft = target.localToGlobal(Offset.zero, ancestor: overlay);
    final rect = targetTopLeft & target.size;
    final size = content.size;
    final direction = Directionality.of(context);

    final overlap = widget.anchorMode == OverlayAnchorMode.overlap;

    final spaceAbove = math.max(
      0.0,
      (overlap ? rect.bottom : rect.top) -
          widget.screenPadding -
          math.max(0, -widget.offset.dy),
    );

    final spaceBelow = math.max(
      0.0,
      overlaySize.height -
          (overlap ? rect.top : rect.bottom) -
          widget.screenPadding -
          math.max(0, widget.offset.dy),
    );

    final spaceLeft = math.max(
      0.0,
      (overlap ? rect.right : rect.left) -
          widget.screenPadding -
          math.max(0.0, -widget.offset.dx),
    );

    final spaceRight = math.max(
      0.0,
      overlaySize.width -
          (overlap ? rect.left : rect.right) -
          widget.screenPadding -
          math.max(0.0, widget.offset.dx),
    );

    bool isVertical = widget.alignment.isVertical;

    final spaceBefore = isVertical ? spaceAbove : spaceLeft;
    final spaceAfter = isVertical ? spaceBelow : spaceRight;

    final wantsBefore =
        isVertical ? widget.alignment.isAbove : widget.alignment.isLeft;

    final preferredSpace = wantsBefore ? spaceBefore : spaceAfter;
    final otherSpace = wantsBefore ? spaceAfter : spaceBefore;

    final contentExtent = isVertical ? size.height : size.width;

    final alignment = widget.maintainAlignment &&
            _position != null &&
            !_forceAlignmentEvaluation
        ? _position!.alignment
        : contentExtent > preferredSpace && otherSpace > preferredSpace
            ? widget.alignment.flipped
            : widget.alignment;
    _forceAlignmentEvaluation = false;

    isVertical = alignment.isVertical;

    final resolvedTargetAnchor = alignment.targetAnchor(
      direction,
      widget.anchorMode,
    );
    final resolvedFollowerAnchor = alignment.followerAnchor(direction);

    // Use a fixed origin on the secondary axis.
    // The primary axis keeps the actual target/follower anchors.
    final targetAnchor = isVertical
        ? Alignment(-1, resolvedTargetAnchor.y)
        : Alignment(resolvedTargetAnchor.x, -1);

    final followerAnchor = isVertical
        ? Alignment(-1, resolvedFollowerAnchor.y)
        : Alignment(resolvedFollowerAnchor.x, -1);

    final double naturalPosition;
    final double minPosition;
    final double maxPosition;
    final double targetOrigin;

    if (isVertical) {
      // Vertical opening: position horizontally.
      final preferredX = resolvedTargetAnchor.x;

      final targetX = rect.left + ((preferredX + 1) / 2) * rect.width;

      final contentX = ((preferredX + 1) / 2) * size.width;

      naturalPosition = targetX - contentX + widget.offset.dx;

      minPosition = widget.screenPadding;
      maxPosition = math.max(
        minPosition,
        overlaySize.width - widget.screenPadding - size.width,
      );

      targetOrigin = rect.left;
    } else {
      // Horizontal opening: position vertically.
      final preferredY = resolvedTargetAnchor.y;

      final targetY = rect.top + ((preferredY + 1) / 2) * rect.height;

      final contentY = ((preferredY + 1) / 2) * size.height;

      naturalPosition = targetY - contentY + widget.offset.dy;

      minPosition = widget.screenPadding;
      maxPosition = math.max(
        minPosition,
        overlaySize.height - widget.screenPadding - size.height,
      );

      targetOrigin = rect.top;
    }

    final clampedPosition = naturalPosition.clamp(minPosition, maxPosition);

    // The overlay is positioned directly in the overlay stack instead of
    // using a CompositedTransformFollower. This keeps OverlayPortal-based
    // widgets (Tooltip, MenuAnchor, DropdownMenu, ...) working inside the
    // overlay content. The primary axis is anchored at the near edge so the
    // reveal animation grows in the right direction.
    _left = null;
    _top = null;
    _right = null;
    _bottom = null;

    if (isVertical) {
      _left = clampedPosition;

      final double nearEdge;
      if (alignment.isAbove) {
        nearEdge = (widget.anchorMode == OverlayAnchorMode.adjacent
                ? rect.top
                : rect.bottom) +
            widget.offset.dy;
        _bottom = overlaySize.height - nearEdge;
      } else {
        nearEdge = (widget.anchorMode == OverlayAnchorMode.adjacent
                ? rect.bottom
                : rect.top) +
            widget.offset.dy;
        _top = nearEdge;
      }
    } else {
      _top = clampedPosition;

      final double nearEdge;
      if (alignment.isLeft) {
        nearEdge = (widget.anchorMode == OverlayAnchorMode.adjacent
                ? rect.left
                : rect.right) +
            widget.offset.dx;
        _right = overlaySize.width - nearEdge;
      } else {
        nearEdge = (widget.anchorMode == OverlayAnchorMode.adjacent
                ? rect.right
                : rect.left) +
            widget.offset.dx;
        _left = nearEdge;
      }
    }

    final effectiveOffset = isVertical
        ? Offset(
            clampedPosition - targetOrigin,
            widget.offset.dy,
          )
        : Offset(
            widget.offset.dx,
            clampedPosition - targetOrigin,
          );

    final availableSpace = isVertical
        ? (alignment.isAbove ? spaceAbove : spaceBelow)
        : (alignment.isLeft ? spaceLeft : spaceRight);

    final next = OverlayPosition(
      alignment: alignment,
      targetAnchor: targetAnchor,
      followerAnchor: followerAnchor,
      offset: effectiveOffset,
      availableHeight: isVertical
          ? availableSpace
          : overlaySize.height - widget.screenPadding * 2,
      size: size,
      targetCenterX: isVertical
          ? rect.center.dx + widget.offset.dx - clampedPosition
          : rect.center.dx,
      targetCenterY:
          isVertical ? rect.center.dy : rect.center.dy - clampedPosition,
      availableWidth: isVertical
          ? overlaySize.width - widget.screenPadding * 2
          : availableSpace,
    );

    final old = _position;
    if (old == null ||
        old.alignment != next.alignment ||
        old.offset != next.offset ||
        old.size != next.size ||
        old.availableHeight != next.availableHeight ||
        old.targetCenterX != next.targetCenterX ||
        old.availableWidth != next.availableWidth ||
        old.targetCenterY != next.targetCenterY) {
      setState(() => _position = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _position;
    final isVertical = p?.alignment.isVertical ?? widget.alignment.isVertical;
    final crossWidth = math.max(
      0.0,
      p?.availableWidth ?? widget.overlaySize.width - widget.screenPadding * 2,
    );

    final crossHeight = math.max(
      0.0,
      p?.availableHeight ??
          widget.overlaySize.height - widget.screenPadding * 2,
    );

    // The cross axis stays inside the overlay, but the opening axis is left
    // unconstrained: if the content does not fit it keeps its natural size and
    // overflows the screen instead of being squashed into an overflow.
    final maxWidth = isVertical ? crossWidth : double.infinity;
    final maxHeight = isVertical ? double.infinity : crossHeight;

    // Keep the content laid out, but invisible, until the first measurement.
    // An unanimated child is measured; its animated parent must be outside.
    return Positioned(
      left: p == null ? 0.0 : _left,
      top: p == null ? 0.0 : _top,
      right: p == null ? null : _right,
      bottom: p == null ? null : _bottom,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            _schedule();
            return false;
          },
          child: SizeChangedLayoutNotifier(
            child: Opacity(
              opacity: p == null ? 0 : 1,
              child: IgnorePointer(
                ignoring: p == null,
                child: p == null
                    ? KeyedSubtree(
                        key: _contentKey,
                        child: widget.contentBuilder(context, null),
                      )
                    : widget.transitionBuilder(
                        context,
                        p,
                        KeyedSubtree(
                          key: _contentKey,
                          child: widget.contentBuilder(context, p),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
