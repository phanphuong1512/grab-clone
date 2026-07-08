import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:customer_app/app.dart';

void main() {
  testWidgets('GrabCustomerApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: GrabCustomerApp(),
      ),
    );

    // Verify GrabCustomerApp is rendered.
    expect(find.byType(GrabCustomerApp), findsOneWidget);
  });
}
