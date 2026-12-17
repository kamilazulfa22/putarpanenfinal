
import 'package:flutter_test/flutter_test.dart';
import 'package:putarpanenfinal/app.dart';

void main() {
  testWidgets('PutarPanen app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PutarPanenApp());

    expect(find.byType(PutarPanenApp), findsOneWidget);
  });
}
