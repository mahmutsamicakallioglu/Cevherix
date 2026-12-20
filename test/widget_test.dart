import 'package:cevherix/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Cevherix ana ekran ve alt menu goruntulenir', (tester) async {
    await tester.pumpWidget(const CevherixApp());

    expect(find.text('Cevherix'), findsOneWidget);
    expect(find.text('Seviyeler'), findsOneWidget);
    expect(find.text('Skorlar'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });
}