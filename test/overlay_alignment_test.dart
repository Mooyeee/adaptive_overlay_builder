import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OverlayAlignment', () {
    test('resolves its axis', () {
      expect(OverlayAlignment.topStart.axis, Axis.vertical);
      expect(OverlayAlignment.bottomEnd.axis, Axis.vertical);
      expect(OverlayAlignment.bottomCenter.isVertical, isTrue);

      expect(OverlayAlignment.leftTop.axis, Axis.horizontal);
      expect(OverlayAlignment.rightBottom.axis, Axis.horizontal);
      expect(OverlayAlignment.leftCenter.isVertical, isFalse);
    });

    test('reports its side', () {
      expect(OverlayAlignment.topStart.isAbove, isTrue);
      expect(OverlayAlignment.topCenter.isAbove, isTrue);
      expect(OverlayAlignment.bottomEnd.isAbove, isFalse);

      expect(OverlayAlignment.leftTop.isLeft, isTrue);
      expect(OverlayAlignment.leftCenter.isLeft, isTrue);
      expect(OverlayAlignment.rightBottom.isLeft, isFalse);
    });

    test('flips to the opposite side', () {
      expect(OverlayAlignment.topStart.flipped, OverlayAlignment.bottomStart);
      expect(OverlayAlignment.topCenter.flipped, OverlayAlignment.bottomCenter);
      expect(OverlayAlignment.bottomEnd.flipped, OverlayAlignment.topEnd);
      expect(OverlayAlignment.leftTop.flipped, OverlayAlignment.rightTop);
      expect(OverlayAlignment.leftCenter.flipped, OverlayAlignment.rightCenter);
      expect(OverlayAlignment.rightBottom.flipped, OverlayAlignment.leftBottom);
    });

    test('resolves the target anchor for vertical alignments', () {
      expect(
        OverlayAlignment.bottomStart.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.adjacent,
        ),
        const Alignment(-1, 1),
      );

      expect(
        OverlayAlignment.bottomStart.targetAnchor(
          TextDirection.rtl,
          OverlayAnchorMode.adjacent,
        ),
        const Alignment(1, 1),
      );

      expect(
        OverlayAlignment.topEnd.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.adjacent,
        ),
        const Alignment(1, -1),
      );

      expect(
        OverlayAlignment.bottomCenter.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.overlap,
        ),
        const Alignment(0, -1),
      );
    });

    test('resolves the target anchor for horizontal alignments', () {
      expect(
        OverlayAlignment.leftTop.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.adjacent,
        ),
        const Alignment(-1, -1),
      );

      expect(
        OverlayAlignment.rightBottom.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.adjacent,
        ),
        const Alignment(1, 1),
      );

      expect(
        OverlayAlignment.rightCenter.targetAnchor(
          TextDirection.ltr,
          OverlayAnchorMode.overlap,
        ),
        const Alignment(-1, 0),
      );
    });

    test('resolves the follower anchor', () {
      expect(
        OverlayAlignment.bottomStart.followerAnchor(TextDirection.ltr),
        const Alignment(-1, -1),
      );
      expect(
        OverlayAlignment.topEnd.followerAnchor(TextDirection.ltr),
        const Alignment(1, 1),
      );
      expect(
        OverlayAlignment.leftTop.followerAnchor(TextDirection.ltr),
        const Alignment(1, -1),
      );
      expect(
        OverlayAlignment.rightBottom.followerAnchor(TextDirection.ltr),
        const Alignment(-1, 1),
      );
    });

    test('resolves the reveal alignment at the anchor edge', () {
      expect(
        OverlayAlignment.bottomStart.revealAlignment,
        Alignment.topCenter,
      );
      expect(OverlayAlignment.topEnd.revealAlignment, Alignment.bottomCenter);
      expect(
        OverlayAlignment.leftCenter.revealAlignment,
        Alignment.centerRight,
      );
      expect(
        OverlayAlignment.rightCenter.revealAlignment,
        Alignment.centerLeft,
      );
    });
  });

  group('OverlayPosition', () {
    test('exposes alignment helpers', () {
      const position = OverlayPosition(
        alignment: OverlayAlignment.topEnd,
        targetAnchor: Alignment(1, -1),
        followerAnchor: Alignment(1, 1),
        offset: Offset.zero,
        availableHeight: 320,
        size: Size(240, 180),
        targetCenterX: 120,
        targetCenterY: 90,
        availableWidth: 800,
      );

      expect(position.isAbove, isTrue);
      expect(position.animationAlignment, Alignment.bottomCenter);
    });
  });
}
