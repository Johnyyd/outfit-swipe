import 'package:flutter_test/flutter_test.dart';
import 'package:outfit_swipe/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const OutfitMatchApp());
    expect(find.text('OutfitMatch'), findsOneWidget);
  });
}
