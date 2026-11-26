import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:adaptive_overlay_builder_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens all four direction overlays together', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open all four'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open all four'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Preferred:'), findsNWidgets(4));
    expect(find.byType(OverlaySurface), findsNWidgets(4));
  });
}
