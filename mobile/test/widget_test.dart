import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sfds_mobile/main.dart';

void main() {
  testWidgets('Splash screen rendering smoke test', (WidgetTester tester) async {
    // Build our app under ProviderScope and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: SfdsApp()));

    // Verify that the App name or text exists
    expect(find.textContaining('Smart Fertilizer'), findsOneWidget);
  });
}
