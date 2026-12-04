import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness({
  OverlayAlignment alignment = OverlayAlignment.bottomStart,
  Alignment anchorAlignment = Alignment.center,
  bool dismissOnOutsideTap = true,
  bool blockOuterInteractions = true,
  bool maintainAlignment = true,
  bool useRootOverlay = true,
  OverlayOverflowBehavior overflowBehavior = OverlayOverflowBehavior.follow,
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
          useRootOverlay: useRootOverlay,
          overflowBehavior: overflowBehavior,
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

  testWidgets('follows the anchor in the same frame as the scroll', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_scrollHarness(controller: controller));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final before = tester.getRect(find.byType(OverlaySurface));

    controller.jumpTo(80);

    // A single frame is enough: the placement is resolved during layout from
    // the anchor's current paint transform, without post-frame hops.
    await tester.pump();

    final after = tester.getRect(find.byType(OverlaySurface));

    expect(after.top, lessThan(before.top));
    expect(after.left, moreOrLessEquals(before.left));
  });

  testWidgets('follows an anchor moved by a paint transform', (tester) async {
    var translation = Offset.zero;
    late StateSetter setTranslation;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setTranslation = setState;
              return Align(
                alignment: Alignment.center,
                child: FractionalTranslation(
                  translation: translation,
                  child: AdaptiveOverlayBuilder(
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
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final before = tester.getRect(find.byType(OverlaySurface));

    // FractionalTranslation only changes a paint transform: no scrollable and
    // no layout of the anchor subtree is involved.
    setTranslation(() => translation = const Offset(0, -0.25));
    await tester.pump();
    await tester.pump();

    final after = tester.getRect(find.byType(OverlaySurface));

    expect(after.top, lessThan(before.top));
  });

  testWidgets('supports nested overlays with OverlayPortal widgets', (
    tester,
  ) async {
    final innerTooltipKey = GlobalKey<TooltipState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AdaptiveOverlayBuilder(
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('outer anchor'),
              ),
              overlay: (context, outer, position) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AdaptiveOverlayBuilder(
                    child: (controller) => FilledButton(
                      onPressed: controller.toggle,
                      child: const Text('inner anchor'),
                    ),
                    overlay: (context, inner, position) => Tooltip(
                      key: innerTooltipKey,
                      message: 'Inner help',
                      triggerMode: TooltipTriggerMode.manual,
                      child: const IconButton(
                        onPressed: _noop,
                        icon: Icon(Icons.info_outline),
                      ),
                    ),
                  ),
                  Tooltip(
                    message: 'Outer help',
                    child: IconButton(
                      onPressed: _noop,
                      icon: const Icon(Icons.help_outline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('outer anchor'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('inner anchor'));
    await tester.pumpAndSettle();

    expect(find.text('inner anchor'), findsOneWidget);
    expect(innerTooltipKey.currentState, isNotNull);

    expect(innerTooltipKey.currentState!.ensureTooltipVisible(), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Inner help'), findsOneWidget);
  });

  testWidgets('closes when the anchor is unmounted', (tester) async {
    var showAnchor = true;
    late StateSetter setShowAnchor;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setShowAnchor = setState;
              return Center(
                child: showAnchor
                    ? AdaptiveOverlayBuilder(
                        child: (controller) => FilledButton(
                          onPressed: controller.toggle,
                          child: const Text('anchor'),
                        ),
                        overlay: (context, controller, position) =>
                            const SizedBox(
                          width: 200,
                          height: 100,
                          child: Text('overlay content'),
                        ),
                      )
                    : const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();
    expect(find.text('overlay content'), findsOneWidget);

    setShowAnchor(() => showAnchor = false);
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsNothing);
  });

  testWidgets('can be closed right after opening', (tester) async {
    late OverlayController controller;
    await tester.pumpWidget(
      _harness(onController: (value) => controller = value),
    );

    controller.open();
    controller.close();
    await tester.pumpAndSettle();

    expect(find.text('overlay content'), findsNothing);
    expect(controller.isOpen, isFalse);
  });

  testWidgets('can target the nearest overlay', (tester) async {
    await tester.pumpWidget(_harness(useRootOverlay: false));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surfaceRect = tester.getRect(find.byType(OverlaySurface));

    expect(surfaceRect.top, moreOrLessEquals(anchorRect.bottom));
    expect(surfaceRect.left, moreOrLessEquals(anchorRect.left));
  });

  testWidgets('follows the anchor outside the screen by default', (
    tester,
  ) async {
    final translation = ValueNotifier(Offset.zero);
    addTearDown(translation.dispose);

    await tester.pumpWidget(
      _movableHarness(
        translation: translation,
        alignment: OverlayAlignment.rightCenter,
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    translation.value = const Offset(0, 400);
    await tester.pump();
    await tester.pump();

    // The default follows the anchor on both axes, even outside the screen.
    expect(tester.getRect(find.byType(OverlaySurface)).top, greaterThan(600));
  });

  testWidgets('can clamp the cross axis', (tester) async {
    final translation = ValueNotifier(Offset.zero);
    addTearDown(translation.dispose);

    await tester.pumpWidget(
      _movableHarness(
        translation: translation,
        alignment: OverlayAlignment.rightCenter,
        overflowBehavior: OverlayOverflowBehavior.clamp,
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    translation.value = const Offset(0, 400);
    await tester.pump();
    await tester.pump();

    final surface = tester.getRect(find.byType(OverlaySurface));

    // rightCenter opens horizontally: the vertical (cross) axis is clamped.
    expect(surface.bottom, lessThanOrEqualTo(600));
  });

  testWidgets('can clamp the opening axis to the screen', (tester) async {
    final translation = ValueNotifier(Offset.zero);
    addTearDown(translation.dispose);

    await tester.pumpWidget(
      _movableHarness(
        translation: translation,
        alignment: OverlayAlignment.bottomCenter,
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    translation.value = const Offset(0, 400);
    await tester.pump();
    await tester.pump();

    // The default lets the opening axis follow the anchor off-screen.
    expect(tester.getRect(find.byType(OverlaySurface)).top, greaterThan(600));

    await tester.pumpWidget(
      _movableHarness(
        translation: translation,
        alignment: OverlayAlignment.bottomCenter,
        overflowBehavior: OverlayOverflowBehavior.clamp,
      ),
    );
    await tester.pumpAndSettle();

    final surface = tester.getRect(find.byType(OverlaySurface));
    expect(surface.bottom, lessThanOrEqualTo(600));
  });

  testWidgets('configures the overflow per screen axis', (tester) async {
    final translation = ValueNotifier(Offset.zero);
    addTearDown(translation.dispose);

    await tester.pumpWidget(
      _movableHarness(
        translation: translation,
        alignment: OverlayAlignment.bottomCenter,
        overflowBehavior: const OverlayOverflowBehavior(
          horizontal: OverlayAxisBehavior.overflow,
          vertical: OverlayAxisBehavior.clamp,
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    translation.value = const Offset(600, 400);
    await tester.pump();
    await tester.pump();

    final surface = tester.getRect(find.byType(OverlaySurface));

    // Horizontal is the cross axis here and overflows; vertical is the opening
    // axis and is clamped.
    expect(surface.left, greaterThan(800));
    expect(surface.bottom, lessThanOrEqualTo(600));
  });

  testWidgets('preserves content state across the measurement pass', (
    tester,
  ) async {
    var initCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AdaptiveOverlayBuilder(
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
              overlay: (context, controller, position) => _StatefulContent(
                onInit: () => initCount++,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(find.text('stateful content'), findsOneWidget);
    expect(initCount, 1);
  });

  testWidgets(
      'flips dynamically while scrolling when maintainAlignment is '
      'false', (tester) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    OverlayPosition? last;

    await tester.pumpWidget(
      _flipHarness(
        scrollController: scrollController,
        maintainAlignment: false,
        onPosition: (position) {
          if (position != null) last = position;
        },
      ),
    );
    await tester.pumpAndSettle();

    scrollController.jumpTo(800);
    await tester.pumpAndSettle();
    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(last!.alignment, OverlayAlignment.bottomStart);

    // The anchor approaches the bottom: the overlay flips above it.
    scrollController.jumpTo(500);
    await tester.pumpAndSettle();

    expect(last!.alignment, OverlayAlignment.topStart);
    var anchor = tester.getRect(find.byType(FilledButton));
    var surface = tester.getRect(find.byType(OverlaySurface));
    expect(surface.bottom, moreOrLessEquals(anchor.top));

    // Back with room below: it flips down again.
    scrollController.jumpTo(800);
    await tester.pumpAndSettle();

    expect(last!.alignment, OverlayAlignment.bottomStart);
    anchor = tester.getRect(find.byType(FilledButton));
    surface = tester.getRect(find.byType(OverlaySurface));
    expect(surface.top, moreOrLessEquals(anchor.bottom));

    // And it keeps toggling.
    scrollController.jumpTo(500);
    await tester.pumpAndSettle();
    expect(last!.alignment, OverlayAlignment.topStart);
  });

  testWidgets('keeps the side while scrolling by default', (tester) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    OverlayPosition? last;

    await tester.pumpWidget(
      _flipHarness(
        scrollController: scrollController,
        maintainAlignment: true,
        onPosition: (position) {
          if (position != null) last = position;
        },
      ),
    );
    await tester.pumpAndSettle();

    scrollController.jumpTo(800);
    await tester.pumpAndSettle();
    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    expect(last!.alignment, OverlayAlignment.bottomStart);

    scrollController.jumpTo(500);
    await tester.pumpAndSettle();

    expect(last!.alignment, OverlayAlignment.bottomStart);
    final anchor = tester.getRect(find.byType(FilledButton));
    final surface = tester.getRect(find.byType(OverlaySurface));
    expect(surface.top, moreOrLessEquals(anchor.bottom));
  });

  testWidgets('lets fixed content overflow instead of shrinking', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(overlayHeight: 700));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surface = tester.getRect(find.byType(OverlaySurface));

    expect(surface.height, 700);
    // Oversized content stays attached to the anchor and overflows the screen
    // instead of being clamped over the anchor.
    expect(surface.top, moreOrLessEquals(anchorRect.bottom));
  });

  testWidgets('clamp does not cover the anchor for oversized content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        overlayHeight: 700,
        overflowBehavior: OverlayOverflowBehavior.clamp,
      ),
    );

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surface = tester.getRect(find.byType(OverlaySurface));

    expect(surface.height, 700);
    expect(surface.top, moreOrLessEquals(anchorRect.bottom));
  });

  testWidgets('follow never covers the anchor when the content does not fit', (
    tester,
  ) async {
    await tester.pumpWidget(_crampedHarness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final anchorRect = tester.getRect(find.byType(FilledButton));
    final surface = tester.getRect(find.byType(OverlaySurface));

    // The cross axis is clamped on screen...
    expect(surface.left, moreOrLessEquals(8));
    // ...but the opening axis stays attached to the anchor and overflows
    // instead of being clamped over it.
    expect(surface.bottom, moreOrLessEquals(anchorRect.top));
    expect(surface.top, lessThan(0));
  });

  testWidgets('follow clamps the initial placement to the screen', (
    tester,
  ) async {
    final translation = ValueNotifier(Offset.zero);
    addTearDown(translation.dispose);

    await tester.pumpWidget(_edgeHarness(translation: translation));

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final before = tester.getRect(find.byType(OverlaySurface));

    // The natural end-aligned position would start off-screen (left < 0).
    expect(before.left, moreOrLessEquals(8));
    expect(before.right, lessThanOrEqualTo(800));

    // Once the anchor moves, the overlay follows it again.
    translation.value = const Offset(400, 0);
    await tester.pump();
    await tester.pump();

    final after = tester.getRect(find.byType(OverlaySurface));
    expect(after.left, greaterThan(before.left + 300));
  });

  testWidgets('re-adapts when the content resizes before the anchor moves', (
    tester,
  ) async {
    await tester.pumpWidget(_growingContentHarness());

    await tester.tap(find.text('anchor'));
    await tester.pumpAndSettle();

    final surface = tester.getRect(find.byType(OverlaySurface));

    expect(surface.width, 400);
    expect(surface.left, moreOrLessEquals(8));
  });
}

Widget _scrollHarness({
  bool blockOuterInteractions = false,
  ScrollController? controller,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ListView(
        controller: controller,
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

Widget _movableHarness({
  required ValueListenable<Offset> translation,
  required OverlayAlignment alignment,
  OverlayOverflowBehavior overflowBehavior = OverlayOverflowBehavior.follow,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: ValueListenableBuilder<Offset>(
          valueListenable: translation,
          builder: (context, offset, child) =>
              Transform.translate(offset: offset, child: child),
          child: AdaptiveOverlayBuilder(
            alignment: alignment,
            overflowBehavior: overflowBehavior,
            child: (controller) => FilledButton(
              onPressed: controller.toggle,
              child: const Text('anchor'),
            ),
            overlay: (context, controller, position) => const SizedBox(
              width: 100,
              height: 100,
              child: Text('overlay content'),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _edgeHarness({
  required ValueListenable<Offset> translation,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.centerLeft,
        child: ValueListenableBuilder<Offset>(
          valueListenable: translation,
          builder: (context, offset, child) =>
              Transform.translate(offset: offset, child: child),
          child: AdaptiveOverlayBuilder(
            alignment: OverlayAlignment.bottomEnd,
            child: (controller) => SizedBox(
              width: 120,
              child: FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
            ),
            overlay: (context, controller, position) => const SizedBox(
              width: 300,
              height: 100,
              child: Text('overlay content'),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _flipHarness({
  required ScrollController scrollController,
  required bool maintainAlignment,
  required ValueChanged<OverlayPosition?> onPosition,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ListView(
        controller: scrollController,
        children: [
          const SizedBox(height: 900),
          Center(
            child: AdaptiveOverlayBuilder(
              alignment: OverlayAlignment.bottomStart,
              maintainAlignment: maintainAlignment,
              child: (controller) => FilledButton(
                onPressed: controller.toggle,
                child: const Text('anchor'),
              ),
              overlay: (context, controller, position) {
                onPosition(position);
                return const SizedBox(
                  width: 200,
                  height: 200,
                  child: Text('overlay content'),
                );
              },
            ),
          ),
          const SizedBox(height: 900),
        ],
      ),
    ),
  );
}

Widget _crampedHarness() {
  return MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 60,
            top: 300,
            child: AdaptiveOverlayBuilder(
              alignment: OverlayAlignment.bottomEnd,
              child: (controller) => SizedBox(
                width: 180,
                child: FilledButton(
                  onPressed: controller.toggle,
                  child: const Text('anchor'),
                ),
              ),
              overlay: (context, controller, position) => const SizedBox(
                width: 380,
                height: 380,
                child: Text('overlay content'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _growingContentHarness() {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.centerLeft,
        child: AdaptiveOverlayBuilder(
          alignment: OverlayAlignment.bottomEnd,
          child: (controller) => SizedBox(
            width: 120,
            child: FilledButton(
              onPressed: controller.toggle,
              child: const Text('anchor'),
            ),
          ),
          overlay: (context, controller, position) => SizedBox(
            width: position == null ? 100 : 400,
            height: 100,
            child: const Text('overlay content'),
          ),
        ),
      ),
    ),
  );
}

class _StatefulContent extends StatefulWidget {
  const _StatefulContent({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_StatefulContent> createState() => _StatefulContentState();
}

class _StatefulContentState extends State<_StatefulContent> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 200,
      height: 100,
      child: Text('stateful content'),
    );
  }
}
