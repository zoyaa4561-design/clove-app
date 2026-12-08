import 'package:flutter_test/flutter_test.dart';
import 'package:clove_fashion/main.dart';

void main() {
  testWidgets('CLOVE app renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CloveApp());
    expect(find.text('CLOVE.'), findsOneWidget);
  });
}
