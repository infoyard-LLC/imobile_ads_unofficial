import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_imobile_bridge_example/main.dart';

void main() {
  testWidgets('example app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Plugin example app'), findsOneWidget);
    expect(find.text('広告表示'), findsOneWidget);
    expect(find.text('インタースティシャル広告表示'), findsOneWidget);
  });
}
