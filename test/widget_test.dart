import 'package:flutter_test/flutter_test.dart';
import 'package:demo/main.dart';

void main() {
  testWidgets('DormEaseApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DormEaseApp());

    // Verify splash screen text is present
    expect(find.text('Preparing your space...'), findsOneWidget);
  });
}
