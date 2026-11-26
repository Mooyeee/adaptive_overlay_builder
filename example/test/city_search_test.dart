import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:adaptive_overlay_builder_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the city picker filters and resizes its overlay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose a city'));
    await tester.pumpAndSettle();

    expect(find.text('Amsterdam'), findsOneWidget);
    expect(find.text('Berlin'), findsOneWidget);

    final before = tester.getSize(find.byType(OverlaySurface));

    await tester.enterText(find.byType(TextField), 'zurich');
    await tester.pumpAndSettle();

    final after = tester.getSize(find.byType(OverlaySurface));

    expect(find.text('Amsterdam'), findsNothing);
    expect(find.text('Zurich'), findsOneWidget);
    expect(after.height, lessThan(before.height));
  });
}
