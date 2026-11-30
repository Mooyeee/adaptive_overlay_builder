import 'package:adaptive_overlay_builder_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the screen edges demo switches overflow behavior', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Open and scroll'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open and scroll'));
    await tester.pumpAndSettle();
    expect(find.text('Follow both axes'), findsOneWidget);

    // Outside tap dismisses the overlay.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Follow both axes'), findsNothing);

    await tester.tap(find.text('Clamp'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open and scroll'));
    await tester.pumpAndSettle();
    expect(find.text('Clamp both axes'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Clamp both axes'), findsNothing);
  });
}
