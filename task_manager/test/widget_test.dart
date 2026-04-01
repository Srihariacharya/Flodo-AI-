import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/main.dart';

void main() {
  testWidgets('App renders TaskFlow title', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskManagerApp());
    expect(find.text('TaskFlow'), findsOneWidget);
  });
}
