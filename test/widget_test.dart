import 'package:carracing/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Game loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CarRacingApp());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
