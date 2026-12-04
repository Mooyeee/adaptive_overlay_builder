import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'overlay_alignment.dart';
import 'overlay_overflow.dart';
import 'overlay_position.dart';

/// Measures the *unanimated* child and resolves its final anchored placement.
///
/// Coordinates are local to the overlay, not necessarily the physical screen.
///
/// The placement is resolved during layout from the anchor's current paint
/// transform, so the overlay follows its anchor within the same frame. This is
/// what a [CompositedTransformFollower] would do, but without a
/// `RenderFollowerLayer`: widgets based on [OverlayPortal] (Tooltip,
/// MenuAnchor, DropdownMenu, ...) can be nested inside the overlay content.
class OverlayPositioner extends SingleChildRenderObjectWidget {
  /// Creates the widget that measures and positions the overlay content.
  const OverlayPositioner({
    super.key,
    required this.anchorKey,
    required this.contentKey,
    required this.onPositionResolved,
    required super.child,
    this.alignment = OverlayAlignment.bottomStart,
    this.anchorMode = OverlayAnchorMode.adjacent,
    this.overflowBehavior = OverlayOverflowBehavior.follow,
    this.offset = Offset.zero,
    this.screenPadding = 8,
    this.maintainAlignment = true,
  });

  /// The key of the anchor used to read its on-screen rectangle.
  final GlobalKey anchorKey;

  /// The key of the unanimated content, whose size drives the placement.
  final GlobalKey contentKey;

  /// Called after layout whenever the resolved geometry changes.
  ///
  /// It is never called during layout: the callback is delivered in a
  /// post-frame callback so the widget layer can rebuild safely.
  final ValueChanged<OverlayPosition> onPositionResolved;

  /// The preferred alignment of the overlay relative to its anchor.
  final OverlayAlignment alignment;

  /// Whether the overlay sits next to or overlaps its anchor.
  final OverlayAnchorMode anchorMode;

  /// How the overlay behaves on each screen axis at the screen edges.
  final OverlayOverflowBehavior overflowBehavior;

  /// Additional offset applied to the overlay's position.
  final Offset offset;

  /// Minimum distance kept between the overlay and the screen edges.
  final double screenPadding;

  /// Whether the initially resolved alignment is kept when the content
  /// changes size.
  final bool maintainAlignment;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderOverlayPositioner(
      anchorKey: anchorKey,
      contentKey: contentKey,
      onPositionResolved: onPositionResolved,
      alignment: alignment,
      anchorMode: anchorMode,
      overflowBehavior: overflowBehavior,
      offset: offset,
      screenPadding: screenPadding,
      maintainAlignment: maintainAlignment,
      textDirection: Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final positioner = renderObject as _RenderOverlayPositioner;
    positioner
      ..anchorKey = anchorKey
      ..contentKey = contentKey
      ..onPositionResolved = onPositionResolved
      ..alignment = alignment
      ..anchorMode = anchorMode
      ..overflowBehavior = overflowBehavior
      ..offset = offset
      ..screenPadding = screenPadding
      ..maintainAlignment = maintainAlignment
      ..textDirection = Directionality.of(context);
  }
}

class _RenderOverlayPositioner extends RenderShiftedBox {
  _RenderOverlayPositioner({
    required this.anchorKey,
    required this.contentKey,
    required this.onPositionResolved,
    required OverlayAlignment alignment,
    required OverlayAnchorMode anchorMode,
    required OverlayOverflowBehavior overflowBehavior,
    required Offset offset,
    required double screenPadding,
    required bool maintainAlignment,
    required TextDirection textDirection,
  })  : _alignment = alignment,
        _anchorMode = anchorMode,
        _overflowBehavior = overflowBehavior,
        _offset = offset,
        _screenPadding = screenPadding,
        _maintainAlignment = maintainAlignment,
        _textDirection = textDirection,
        super(null);

  GlobalKey anchorKey;
  GlobalKey contentKey;
  ValueChanged<OverlayPosition> onPositionResolved;

  OverlayAlignment get alignment => _alignment;
  OverlayAlignment _alignment;
  set alignment(OverlayAlignment value) {
    if (value == _alignment) return;
    _alignment = value;
    // A changed preferred side must win over maintainAlignment.
    _forceAlignmentEvaluation = true;
    _needsReadapt = true;
    markNeedsLayout();
  }

  OverlayAnchorMode get anchorMode => _anchorMode;
  OverlayAnchorMode _anchorMode;
  set anchorMode(OverlayAnchorMode value) {
    if (value == _anchorMode) return;
    _anchorMode = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  OverlayOverflowBehavior get overflowBehavior => _overflowBehavior;
  OverlayOverflowBehavior _overflowBehavior;
  set overflowBehavior(OverlayOverflowBehavior value) {
    if (value == _overflowBehavior) return;
    _overflowBehavior = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  Offset get offset => _offset;
  Offset _offset;
  set offset(Offset value) {
    if (value == _offset) return;
    _offset = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  double get screenPadding => _screenPadding;
  double _screenPadding;
  set screenPadding(double value) {
    if (value == _screenPadding) return;
    _screenPadding = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  bool get maintainAlignment => _maintainAlignment;
  bool _maintainAlignment;
  set maintainAlignment(bool value) {
    if (value == _maintainAlignment) return;
    _maintainAlignment = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    _needsReadapt = true;
    markNeedsLayout();
  }

  OverlayAlignment? _resolvedAlignment;
  bool _forceAlignmentEvaluation = false;
  Rect? _lastAnchorRect;

  // Follow offsets captured when the overlay is laid out for the first time
  // (or after a layout change while the anchor is stationary). They keep the
  // initial placement inside the screen and let the overlay follow the anchor
  // by the same delta afterwards.
  bool _adapted = false;
  bool _needsReadapt = false;
  double _crossOffset = 0;
  double _openingOffset = 0;
  Rect? _previousAnchorRect;
  Size? _previousContentSize;
  Size? _previousOverlaySize;

  OverlayPosition? _lastNotifiedPosition;
  OverlayPosition? _pendingPosition;
  bool _notificationScheduled = false;

  int? _frameCallbackId;

  @override
  bool get sizedByParent => true;

  @override
  void performResize() {
    size = constraints.biggest;
  }

  @override
  void performLayout() {
    // Re-layout on the next scheduled frame so the overlay keeps following the
    // anchor even when only a paint transform changed (animated Transform,
    // SlideTransition, ...). This mirrors what Flutter does for
    // OverlayPortal.overlayChildLayoutBuilder.
    _frameCallbackId ??= SchedulerBinding.instance.scheduleFrameCallback(
      _onFrame,
      scheduleNewFrame: false,
    );

    final child = this.child;
    if (child == null) return;

    // Only the cross axis is constrained: if the content does not fit on the
    // opening axis it keeps its natural size instead of being squashed.
    final isVertical = _alignment.isVertical;
    final maxWidth = isVertical
        ? math.max(0.0, size.width - _screenPadding * 2)
        : double.infinity;
    final maxHeight = isVertical
        ? double.infinity
        : math.max(0.0, size.height - _screenPadding * 2);

    child.layout(
      BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
      parentUsesSize: true,
    );

    // Reading the anchor transform and the measured content size requires the
    // layout-callback scope: ancestors may read child sizes while computing
    // their paint transform, and the content is not our direct child.
    Rect? anchorRect;
    Size? contentSize;
    invokeLayoutCallback((_) {
      final anchor = anchorKey.currentContext?.findRenderObject() as RenderBox?;
      if (anchor != null && anchor.attached && anchor.hasSize) {
        final rect = MatrixUtils.transformRect(
          anchor.getTransformTo(this),
          Offset.zero & anchor.size,
        );
        if (rect.isFinite) _lastAnchorRect = rect;
      }
      anchorRect = _lastAnchorRect;
      if (anchorRect == null) return;

      final contentBox =
          contentKey.currentContext?.findRenderObject() as RenderBox?;
      contentSize = contentBox != null && contentBox.hasSize
          ? contentBox.size
          : child.size;
    });

    if (anchorRect == null || contentSize == null) return;

    final rect = anchorRect!;
    final measured = contentSize!;
    final moved = _previousAnchorRect != null && _previousAnchorRect != rect;
    final contentChanged =
        _previousContentSize != null && _previousContentSize != measured;
    final overlayChanged =
        _previousOverlaySize != null && _previousOverlaySize != size;

    // Re-adapt on the first layout, on layout changes and when the content
    // resizes while the anchor is stationary (the second measurement pass, a
    // search field growing, ...). Once the anchor starts moving the offsets are
    // kept, so the overlay follows it instead of being clamped again.
    final adapt = !_adapted ||
        _needsReadapt ||
        overlayChanged ||
        (contentChanged && !moved);

    final placement = _resolvePlacement(
      rect,
      measured,
      child.size,
      adapt: adapt,
    );

    _adapted = true;
    _needsReadapt = false;
    _previousAnchorRect = rect;
    _previousContentSize = measured;
    _previousOverlaySize = size;

    final childParentData = child.parentData! as BoxParentData;
    childParentData.offset = placement.offset;

    _reportPosition(placement.position);
  }

  void _onFrame(Duration _) {
    _frameCallbackId = null;
    if (attached) markNeedsLayout();
  }

  _Placement _resolvePlacement(
    Rect rect,
    Size contentSize,
    Size childSize, {
    required bool adapt,
  }) {
    final overlaySize = size;
    final direction = _textDirection;
    final overlap = _anchorMode == OverlayAnchorMode.overlap;

    final spaceAbove = math.max(
      0.0,
      (overlap ? rect.bottom : rect.top) -
          _screenPadding -
          math.max(0, -_offset.dy),
    );

    final spaceBelow = math.max(
      0.0,
      overlaySize.height -
          (overlap ? rect.top : rect.bottom) -
          _screenPadding -
          math.max(0, _offset.dy),
    );

    final spaceLeft = math.max(
      0.0,
      (overlap ? rect.right : rect.left) -
          _screenPadding -
          math.max(0.0, -_offset.dx),
    );

    final spaceRight = math.max(
      0.0,
      overlaySize.width -
          (overlap ? rect.left : rect.right) -
          _screenPadding -
          math.max(0.0, _offset.dx),
    );

    final preferred = _alignment;
    bool isVertical = preferred.isVertical;

    final spaceBefore = isVertical ? spaceAbove : spaceLeft;
    final spaceAfter = isVertical ? spaceBelow : spaceRight;

    final wantsBefore = isVertical ? preferred.isAbove : preferred.isLeft;

    final preferredSpace = wantsBefore ? spaceBefore : spaceAfter;
    final otherSpace = wantsBefore ? spaceAfter : spaceBefore;

    final contentExtent = isVertical ? contentSize.height : contentSize.width;

    final alignment = _maintainAlignment &&
            _resolvedAlignment != null &&
            !_forceAlignmentEvaluation
        ? _resolvedAlignment!
        : contentExtent > preferredSpace && otherSpace > preferredSpace
            ? preferred.flipped
            : preferred;
    _forceAlignmentEvaluation = false;
    final alignmentChanged =
        _resolvedAlignment != null && _resolvedAlignment != alignment;
    _resolvedAlignment = alignment;
    // A dynamic flip moved the overlay to the other side: its follow offsets
    // belong to the previous side, so adapt them again.
    final adaptOffsets = adapt || alignmentChanged;

    isVertical = alignment.isVertical;

    final resolvedTargetAnchor = alignment.targetAnchor(
      direction,
      _anchorMode,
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
      final contentX = ((preferredX + 1) / 2) * contentSize.width;

      naturalPosition = targetX - contentX + _offset.dx;

      minPosition = _screenPadding;
      maxPosition = math.max(
        minPosition,
        overlaySize.width - _screenPadding - contentSize.width,
      );

      targetOrigin = rect.left;
    } else {
      // Horizontal opening: position vertically.
      final preferredY = resolvedTargetAnchor.y;
      final targetY = rect.top + ((preferredY + 1) / 2) * rect.height;
      final contentY = ((preferredY + 1) / 2) * contentSize.height;

      naturalPosition = targetY - contentY + _offset.dy;

      minPosition = _screenPadding;
      maxPosition = math.max(
        minPosition,
        overlaySize.height - _screenPadding - contentSize.height,
      );

      targetOrigin = rect.top;
    }

    final horizontalClamps =
        _overflowBehavior.horizontal == OverlayAxisBehavior.clamp;
    final verticalClamps =
        _overflowBehavior.vertical == OverlayAxisBehavior.clamp;

    final crossClamps = isVertical ? horizontalClamps : verticalClamps;
    final openingClamps = isVertical ? verticalClamps : horizontalClamps;

    // The cross axis always positions the overlay on screen when it is first
    // laid out; afterwards a follow axis keeps moving with the anchor by the
    // same delta instead of being clamped again.
    final crossClamped = naturalPosition.clamp(minPosition, maxPosition);
    if (adaptOffsets) {
      _crossOffset = crossClamps ? 0 : crossClamped - naturalPosition;
    }
    final clampedPosition =
        crossClamps ? crossClamped : naturalPosition + _crossOffset;

    // The opening axis is anchored at the edge nearest to the anchor, so the
    // reveal animation grows in the right direction. The offset is resolved
    // from the unanimated content size: the animated child keeps its near edge
    // at that offset while it grows.
    //
    // The clamp is skipped when the content is larger than the overlay, so
    // oversized content stays attached to the anchor and overflows instead of
    // being clamped over it. The initial placement of a follow axis is only
    // clamped away from the anchor, so it never covers the anchor either.
    double clampOpeningEdge(
      double lead,
      double contentExtent,
      double overlayExtent,
    ) {
      final available = overlayExtent - _screenPadding * 2;
      if (contentExtent > available) return lead;
      final max = math.max(
        _screenPadding,
        overlayExtent - _screenPadding - contentExtent,
      );
      return lead.clamp(_screenPadding, max);
    }

    double resolveOpeningLead({
      required double animatedLead,
      required double fullNaturalLead,
      required double contentExtent,
      required double overlayExtent,
      required bool growsBefore,
    }) {
      final clamped = clampOpeningEdge(
        fullNaturalLead,
        contentExtent,
        overlayExtent,
      );
      final safeClamped = growsBefore
          ? math.min(fullNaturalLead, clamped)
          : math.max(fullNaturalLead, clamped);
      if (adaptOffsets) _openingOffset = safeClamped - fullNaturalLead;
      final offset = openingClamps ? clamped - fullNaturalLead : _openingOffset;
      return animatedLead + offset;
    }

    final double childX;
    final double childY;

    if (isVertical) {
      childX = clampedPosition;

      final double nearEdge;
      final double fullNaturalLead;
      final double animatedLead;
      if (alignment.isAbove) {
        nearEdge = (overlap ? rect.bottom : rect.top) + _offset.dy;
        fullNaturalLead = nearEdge - contentSize.height;
        animatedLead = nearEdge - childSize.height;
      } else {
        nearEdge = (overlap ? rect.top : rect.bottom) + _offset.dy;
        fullNaturalLead = nearEdge;
        animatedLead = nearEdge;
      }
      childY = resolveOpeningLead(
        animatedLead: animatedLead,
        fullNaturalLead: fullNaturalLead,
        contentExtent: contentSize.height,
        overlayExtent: overlaySize.height,
        growsBefore: alignment.isAbove,
      );
    } else {
      childY = clampedPosition;

      final double nearEdge;
      final double fullNaturalLead;
      final double animatedLead;
      if (alignment.isLeft) {
        nearEdge = (overlap ? rect.right : rect.left) + _offset.dx;
        fullNaturalLead = nearEdge - contentSize.width;
        animatedLead = nearEdge - childSize.width;
      } else {
        nearEdge = (overlap ? rect.left : rect.right) + _offset.dx;
        fullNaturalLead = nearEdge;
        animatedLead = nearEdge;
      }
      childX = resolveOpeningLead(
        animatedLead: animatedLead,
        fullNaturalLead: fullNaturalLead,
        contentExtent: contentSize.width,
        overlayExtent: overlaySize.width,
        growsBefore: alignment.isLeft,
      );
    }

    final availableSpace = isVertical
        ? (alignment.isAbove ? spaceAbove : spaceBelow)
        : (alignment.isLeft ? spaceLeft : spaceRight);

    final position = OverlayPosition(
      alignment: alignment,
      targetAnchor: targetAnchor,
      followerAnchor: followerAnchor,
      offset: isVertical
          ? Offset(
              clampedPosition - targetOrigin,
              _offset.dy,
            )
          : Offset(
              _offset.dx,
              clampedPosition - targetOrigin,
            ),
      availableHeight:
          isVertical ? availableSpace : overlaySize.height - _screenPadding * 2,
      size: contentSize,
      targetCenterX: isVertical
          ? rect.center.dx + _offset.dx - clampedPosition
          : rect.center.dx,
      targetCenterY:
          isVertical ? rect.center.dy : rect.center.dy - clampedPosition,
      availableWidth:
          isVertical ? overlaySize.width - _screenPadding * 2 : availableSpace,
    );

    return _Placement(
      position: position,
      offset: Offset(childX, childY),
    );
  }

  void _reportPosition(OverlayPosition position) {
    if (position == _lastNotifiedPosition) return;
    _pendingPosition = position;
    if (_notificationScheduled) return;

    _notificationScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notificationScheduled = false;
      final pending = _pendingPosition;
      if (!attached || pending == null) return;
      if (pending == _lastNotifiedPosition) return;
      _lastNotifiedPosition = pending;
      onPositionResolved(pending);
    });
  }

  @override
  void dispose() {
    final callbackId = _frameCallbackId;
    if (callbackId != null) {
      _frameCallbackId = null;
      SchedulerBinding.instance.cancelFrameCallbackWithId(callbackId);
    }
    super.dispose();
  }
}

class _Placement {
  const _Placement({required this.position, required this.offset});

  final OverlayPosition position;
  final Offset offset;
}
