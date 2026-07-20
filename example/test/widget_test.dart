import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('Demo app renders tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const DemoApp());

    // Verify the app bar title
    expect(find.text('fl_core_third Demo'), findsOneWidget);

    // Verify tabs are present
    expect(find.text('Image'), findsOneWidget);
    expect(find.text('Format'), findsOneWidget);
    expect(find.text('Crypto'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);

    // Verify some content on the first tab
    expect(find.text('Network Image'), findsOneWidget);
    expect(find.text('Date Formatting (DateTimeExtension)'), findsOneWidget);
  });
}
