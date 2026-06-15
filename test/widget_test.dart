import 'package:flutter_test/flutter_test.dart';
import 'package:smartgeokai_mobile/app.dart';

void main() {
  testWidgets('SmartGeoKaiApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartGeoKaiApp());

    expect(find.byType(SmartGeoKaiApp), findsOneWidget);
  });
}
