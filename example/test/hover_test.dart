import 'dart:ui' show PointerDeviceKind;

import 'package:adaptive_overlay_builder_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hovering the reactions overlay', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('React'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('React'));
    await tester.pumpAndSettle();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.favorite_rounded)));
    await tester.pump(const Duration(milliseconds: 600));

    await mouse.moveTo(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('hovering the draggable close button', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drag me'));
    await tester.pumpAndSettle();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.close_rounded)));
    await tester.pump(const Duration(milliseconds: 600));

    await mouse.moveTo(const Offset(10, 10));
    await tester.pumpAndSettle();
  });
}
