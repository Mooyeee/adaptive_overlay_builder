import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness({
  OverlayAlignment alignment = OverlayAlignment.bottomStart,
  Alignment anchorAlignment = Alignment.center,
  bool dismissOnOutsideTap = true,
  bool blockOuterInteractions = true,
  bool maintainAlignment = true,
  double overlayHeight = 100,
  Widget Function(BuildContext context, Widget child, OverlayRevealInfo reveal)?
      surfaceBuilder,
  void Function(OverlayController controller)? onController,
  void Function(OverlayPosition? position)? onPosition,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: anchorAlignment,
        child: AdaptiveOverlayBuilder(
          alignment: alignment,
          dismissOnOutsideTap: dismissOnOutsideTap,
          blockOuterInteractions: blockOuterInteractions,
          maintainAlignment: maintainAlignment,
          surfaceBuilder: surfaceBuilder,
          child: (controller) {
            onController?.call(controller);
            return FilledButton(
              onPressed: controller.toggle,
              child: const Text('anchor'),
            );
          },
          overlay: (context, controller, position) {
            onPosition?.call(position);
            return SizedBox(
              width: 200,
              height: overlayHeight,
              child: TextButton(
                onPressed: controller.close,
                child: const Text('overlay content'),
              ),
            );
          },
        ),
      ),
    ),
  );
}

void _noop() {}

void main() {
  testWidgets('is closed initially', (tester) async {
    await tester.pumpWidget(_harness());

    expect(find.text('anchor'), findsOneWidget);
    expect(find.text('overlay content'), findsNothing);
  });

  testWidgets('opens when the anchor is tapped', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsOneWidget);
  });

  testWidgets('closes when the anchor is tapped again', (tester) async {
    await tester.pumpWidget(
      _harness(dismissOnOutsideTap: false, blockOuterInteractions: false),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    expect(find.text('overlay content'), findsOneWidget);

    // The translucent backdrop lets the tap through to the anchor, which
    // toggles the overlay closed.
    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsNothing);
  });

  testWidgets('closes on outside tap', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 590));
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsNothing);
  });

  testWidgets('stays open on outside tap when disabled', (tester) async {
    await tester.pumpWidget(_harness(dismissOnOutsideTap: false));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 590));
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsOneWidget);
  });

  testWidgets('can be closed from the overlay content', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('overlay content'));
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsNothing);
  });

  testWidgets('updates the controller state', (tester) async {
    late OverlayController controller;
    await tester.pumpWidget(
      _harness(
        onController: (value) => controller = value,
        onPosition: (_) {},
      ),
    );

    expect(controller.isOpen, isFalse);

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);

    controller.close();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);
  });

  testWidgets('flips when there is no room below the anchor', (tester) async {
    OverlayPosition? resolved;
    await tester.pumpWidget(
      _harness(
        alignment: OverlayAlignment.bottomStart,
        anchorAlignment: Alignment.bottomCenter,
        overlayHeight: 300,
        onPosition: (position) {
          if (position != null) resolved = position;
        },
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(resolved, isNotNull);
    expect(resolved!.alignment, OverlayAlignment.topStart);
    expect(resolved!.isAbove, isTrue);
    expect(resolved!.size.height, 300);
  });

  testWidgets('keeps the preferred alignment when it fits', (tester) async {
    OverlayPosition? resolved;
    await tester.pumpWidget(
      _harness(
        alignment: OverlayAlignment.bottomStart,
        onPosition: (position) {
          if (position != null) resolved = position;
        },
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(resolved, isNotNull);
    expect(resolved!.alignment, OverlayAlignment.bottomStart);
    expect(resolved!.availableHeight, greaterThan(0));
  });

  testWidgets('wraps the overlay content in a default surface', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(find.byType(OverlaySurface), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OverlaySurface),
        matching: find.text('overlay content'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('paints the surface outside the reveal clip', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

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

  testWidgets('uses a custom surface builder', (tester) async {
    await tester.pumpWidget(
      _harness(
        surfaceBuilder: (context, child, reveal) => DecoratedBox(
          key: const Key('custom-surface'),
          decoration: const BoxDecoration(color: Colors.amber),
          child: child,
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('custom-surface')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('custom-surface')),
        matching: find.text('overlay content'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('passes the resolved reveal to the surface builder', (
    tester,
  ) async {
    OverlayRevealInfo? received;
    await tester.pumpWidget(
      _harness(
        anchorAlignment: Alignment.bottomCenter,
        overlayHeight: 300,
        surfaceBuilder: (context, child, reveal) {
          received = reveal;
          return OverlaySurface(reveal: reveal, child: child);
        },
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(received, isNotNull);
    expect(received!.alignment, OverlayAlignment.topStart);
    expect(received!.edge, Alignment.bottomCenter);
    expect(received!.growsUp, isTrue);
  });

  testWidgets('re-evaluates when the preferred alignment changes', (
    tester,
  ) async {
    var alignment = OverlayAlignment.bottomStart;
    OverlayPosition? resolved;
    late StateSetter setAlignment;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setAlignment = setState;
              return Align(
                alignment: Alignment.center,
                child: AdaptiveOverlayBuilder(
                  alignment: alignment,
                  child: (controller) => FilledButton(
                    onPressed: controller.toggle,
                    child: const Text('anchor'),
                  ),
                  overlay: (context, controller, position) {
                    if (position != null) resolved = position;
                    return const SizedBox(
                      width: 200,
                      height: 100,
                      child: Text('overlay content'),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(resolved!.alignment, OverlayAlignment.bottomStart);

    setAlignment(() => alignment = OverlayAlignment.topStart);
    await tester.pumpAndSettle();

    expect(resolved!.alignment, OverlayAlignment.topStart);
    expect(resolved!.isAbove, isTrue);

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surfaceRect = tester.getRect(find.byType(OverlaySurface));
    expect(surfaceRect.bottom, moreOrLessEquals(anchorRect.top));
  });

  testWidgets('anchors the surface below the anchor', (tester) async {
    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surfaceRect = tester.getRect(find.byType(OverlaySurface));

    expect(surfaceRect.top, moreOrLessEquals(anchorRect.bottom));
    expect(surfaceRect.left, moreOrLessEquals(anchorRect.left));
  });

  testWidgets('anchors the surface beside the anchor', (tester) async {
    await tester.pumpWidget(
      _harness(alignment: OverlayAlignment.rightCenter),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surfaceRect = tester.getRect(find.byType(OverlaySurface));

    expect(surfaceRect.left, moreOrLessEquals(anchorRect.right));
    expect(
      surfaceRect.center.dy,
      moreOrLessEquals(anchorRect.center.dy),
    );
  });

  testWidgets('supports OverlayPortal widgets such as Tooltip inside', (
    tester,
  ) async {
    final tooltipKey = GlobalKey<TooltipState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AdaptiveOverlayBuilder(
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
              overlay: (context, controller, position) => Tooltip(
                key: tooltipKey,
                message: 'Helpful',
                triggerMode: TooltipTriggerMode.manual,
                child: const IconButton(
                  onPressed: _noop,
                  icon: Icon(Icons.info_outline),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(tooltipKey.currentState!.ensureTooltipVisible(), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Helpful'), findsOneWidget);
  });

  testWidgets('supports MenuAnchor inside the overlay', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AdaptiveOverlayBuilder(
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
              overlay: (context, controller, position) => MenuAnchor(
                menuChildren: [
                  MenuItemButton(
                    onPressed: _noop,
                    child: const Text('Menu item'),
                  ),
                ],
                builder: (context, menuController, child) => IconButton(
                  onPressed: menuController.open,
                  icon: const Icon(Icons.more_horiz),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();

    expect(find.text('Menu item'), findsOneWidget);
  });

  testWidgets('follows the anchor when its scrollable moves', (tester) async {
    await tester.pumpWidget(_scrollHarness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final before = tester.getRect(find.byType(OverlaySurface));

    await tester.dragFrom(const Offset(50, 500), const Offset(0, -100));
    await tester.pumpAndSettle();

    final after = tester.getRect(find.byType(OverlaySurface));

    expect(after.top, lessThan(before.top));
  });

  testWidgets('blocks page scroll when blockOuterInteractions is true', (
    tester,
  ) async {
    await tester.pumpWidget(_scrollHarness(blockOuterInteractions: true));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final before = tester.getRect(find.byType(OverlaySurface));

    await tester.dragFrom(const Offset(50, 500), const Offset(0, -100));
    await tester.pumpAndSettle();

    final after = tester.getRect(find.byType(OverlaySurface));

    expect(after.top, moreOrLessEquals(before.top));
  });

  testWidgets('follows the anchor when the window metrics change', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_harness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final beforeAnchor = tester.getRect(find.byType(FilledButton));

    tester.view.physicalSize = const Size(1000, 700);
    await tester.pumpAndSettle();

    final afterAnchor = tester.getRect(find.byType(FilledButton));
    final afterSurface = tester.getRect(find.byType(OverlaySurface));

    expect(afterAnchor.center.dx, isNot(beforeAnchor.center.dx));
    expect(afterSurface.left, moreOrLessEquals(afterAnchor.left));
    expect(afterSurface.top, moreOrLessEquals(afterAnchor.bottom));

    // Shrinking keeps using fresh overlay bounds for clamping.
    tester.view.physicalSize = const Size(300, 800);
    await tester.pumpAndSettle();

    final narrowAnchor = tester.getRect(find.byType(FilledButton));
    final narrowSurface = tester.getRect(find.byType(OverlaySurface));

    expect(narrowSurface.right, lessThanOrEqualTo(300));
    expect(narrowSurface.top, moreOrLessEquals(narrowAnchor.bottom));
  });

  testWidgets('lets fixed content overflow instead of shrinking', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(overlayHeight: 700));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(OverlaySurface)).height, 700);
  });
}

Widget _scrollHarness({bool blockOuterInteractions = false}) {
  return MaterialApp(
    home: Scaffold(
      body: ListView(
        children: [
          const SizedBox(height: 250),
          Center(
            child: AdaptiveOverlayBuilder(
              blockOuterInteractions: blockOuterInteractions,
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
              overlay: (context, controller, position) => const SizedBox(
                width: 200,
                height: 100,
                child: Text('overlay content'),
              ),
            ),
          ),
          const SizedBox(height: 900),
        ],
      ),
    ),
  );
}
