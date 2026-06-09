import 'package:bananacavendish/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SagingAI app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const SagingApp());
    await tester.pump();
    expect(find.textContaining('Saging'), findsWidgets);
  });
}
