import 'package:flutter_test/flutter_test.dart';

import 'package:attendx/main.dart';

void main() {
  testWidgets('AttendX app loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AttendXApp());
    expect(find.text('AttendX'), findsOneWidget);
  });
}
