import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_sudoku/main.dart';

void main() {
  testWidgets('App launches and shows MINIMAL text', (WidgetTester tester) async {
    await tester.pumpWidget(const MinimalSudokuApp());
    await tester.pumpAndSettle();
    expect(find.text('MINIMAL'), findsOneWidget);
  });
}
