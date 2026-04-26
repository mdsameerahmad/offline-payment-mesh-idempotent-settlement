// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:upi_mesh_app/app.dart';

void main() {
  testWidgets('renders UPI Mesh home shell', (WidgetTester tester) async {
    await tester.pumpWidget(const UpiMeshApp());
    await tester.pumpAndSettle();

    expect(find.text('UPI Mesh Pay'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Pay'), findsOneWidget);
  });
}
