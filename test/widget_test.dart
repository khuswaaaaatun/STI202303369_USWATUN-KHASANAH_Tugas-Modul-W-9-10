import 'package:flutter_test/flutter_test.dart';
import 'package:data_playground/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const DataPlaygroundApp());
    expect(find.text('Data Playground (Tugas W9-10)'), findsOneWidget);
  });
}
