import 'package:adaptive_overlay_builder_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the draggable anchor flips its overlay', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    expect(find.text('Drag me'), findsOneWidget);

    await tester.tap(find.text('Drag me'));
    await tester.pumpAndSettle();

    // The button starts at the bottom, so the panel flips above it.
    expect(find.text('Resolved: topEnd'), findsOneWidget);
  });

  testWidgets('the overlay follows the anchor to a new position', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.drag(find.text('Drag me'), const Offset(-400, -300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drag me'));
    await tester.pumpAndSettle();

    // In the middle of the screen there is room below the anchor again.
    expect(find.text('Resolved: bottomEnd'), findsOneWidget);
  });

  testWidgets('the preferred alignment can be changed', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drag me'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('topStart'));
    await tester.pumpAndSettle();

    expect(find.text('Resolved: topStart'), findsOneWidget);
  });
}
