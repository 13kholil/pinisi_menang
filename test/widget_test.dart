import 'package:flutter_test/flutter_test.dart';

import 'package:pinisi_menang/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PinisiMenangApp());
    await tester.pump();
  });
}
