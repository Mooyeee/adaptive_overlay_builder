import 'package:adaptive_overlay_builder/src/overlay_alignment.dart';
import 'package:adaptive_overlay_builder/src/overlay_animated_section.dart';
import 'package:adaptive_overlay_builder/src/overlay_reveal_info.dart';
import 'package:adaptive_overlay_builder/src/overlay_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OverlayRevealInfo', () {
    test('describes the resolved reveal', () {
      const down = OverlayRevealInfo(OverlayAlignment.bottomStart);
      expect(down.axis, Axis.vertical);
      expect(down.edge, Alignment.topCenter);
      expect(down.direction, const Offset(0, 1));
      expect(down.growsDown, isTrue);
      expect(down.growsUp, isFalse);
      expect(down.growsLeft, isFalse);
      expect(down.growsRight, isFalse);

      const up = OverlayRevealInfo(OverlayAlignment.topEnd);
      expect(up.edge, Alignment.bottomCenter);
      expect(up.direction, const Offset(0, -1));
      expect(up.growsUp, isTrue);

      const right = OverlayRevealInfo(OverlayAlignment.rightCenter);
      expect(right.axis, Axis.horizontal);
      expect(right.edge, Alignment.centerLeft);
      expect(right.direction, const Offset(1, 0));
      expect(right.growsRight, isTrue);

      const left = OverlayRevealInfo(OverlayAlignment.leftBottom);
      expect(left.edge, Alignment.centerRight);
      expect(left.direction, const Offset(-1, 0));
      expect(left.growsLeft, isTrue);
    });
  });

  Widget harness({
    required bool expand,
    Axis axis = Axis.vertical,
  }) {
    final reveal = OverlayRevealInfo(
      axis == Axis.vertical
          ? OverlayAlignment.bottomCenter
          : OverlayAlignment.rightCenter,
    );

    return MaterialApp(
      home: Center(
        child: OverlayAnimatedSection(
          expand: expand,
          reveal: reveal,
          animationDismissed: () {},
          surfaceBuilder: (context, child, reveal) =>
              OverlaySurface(reveal: reveal, child: child),
          child: const SizedBox(width: 120, height: 80),
        ),
      ),
    );
  }

  Size surfaceSize(WidgetTester tester) {
    return tester.getSize(find.byType(OverlaySurface));
  }

  testWidgets('clips the content inside the surface, not the surface', (
    tester,
  ) async {
    await tester.pumpWidget(harness(expand: true));
    await tester.pumpAndSettle();

    // The reveal clip must be a descendant of the surface, so the surface
    // and its shadow are painted outside of it.
    expect(
      find.descendant(
        of: find.byType(OverlaySurface),
        matching: find.byType(ClipRect),
      ),
      findsWidgets,
    );
    expect(
      find.ancestor(
        of: find.byType(OverlaySurface),
        matching: find.byType(ClipRect),
      ),
      findsNothing,
    );
  });

  testWidgets('grows in height from the anchor edge', (tester) async {
    await tester.pumpWidget(harness(expand: false));
    await tester.pump();

    expect(surfaceSize(tester), const Size(120, 0));

    await tester.pumpWidget(harness(expand: true));
    await tester.pump(const Duration(milliseconds: 100));

    final mid = surfaceSize(tester);
    expect(mid.width, 120);
    expect(mid.height, greaterThan(0));
    expect(mid.height, lessThan(80));

    await tester.pumpAndSettle();

    expect(surfaceSize(tester), const Size(120, 80));
  });

  testWidgets('grows in width for horizontal alignments', (tester) async {
    await tester.pumpWidget(harness(expand: true, axis: Axis.horizontal));
    await tester.pump(const Duration(milliseconds: 100));

    final mid = surfaceSize(tester);
    expect(mid.height, 80);
    expect(mid.width, greaterThan(0));
    expect(mid.width, lessThan(120));

    await tester.pumpAndSettle();

    expect(surfaceSize(tester), const Size(120, 80));
  });
}
