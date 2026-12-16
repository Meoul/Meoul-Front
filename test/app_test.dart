import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/app.dart';

void main() {
  testWidgets('앱이 뜬다', (tester) async {
    await tester.pumpWidget(const MeoulApp());
    expect(find.text('MEOUL'), findsOneWidget);
  });
}
