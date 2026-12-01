
import 'package:flutter_test/flutter_test.dart';
import 'package:mamzen/main.dart';

void main() {
  testWidgets('MamZen app test', (WidgetTester tester) async {
    await tester.pumpWidget(const MamZenApp());

    expect(find.text('MamZen'), findsOneWidget);
  });
}
