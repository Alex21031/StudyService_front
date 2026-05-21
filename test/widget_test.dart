import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/app.dart';

void main() {
  testWidgets('App shell renders dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyServiceApp());
    await tester.pumpAndSettle();

    expect(find.text('Backend connection'), findsOneWidget);
    expect(find.text('Authentication'), findsOneWidget);
  });
}
