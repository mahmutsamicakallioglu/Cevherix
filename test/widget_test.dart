import 'package:cevherix/main.dart';
import 'package:cevherix/models/daily_quest.dart';
import 'package:cevherix/models/score_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Cevherix ana ekran ve alt menu goruntulenir', (tester) async {
    await tester.pumpWidget(const CevherixApp());

    expect(find.text('Cevherix'), findsOneWidget);
    expect(find.text('Seviyeler'), findsOneWidget);
    expect(find.text('Skorlar'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });

  test('ScoreEntry.fromDummyJson ve DailyQuest.fromJson dogru cozumlenir', () {
    final entry = ScoreEntry.fromDummyJson({
      'id': 5,
      'firstName': 'Emily',
      'lastName': 'Johnson',
      'username': 'emilys',
      'age': 28,
      'image': 'https://dummyjson.com/icon/emilys/128',
      'address': {'country': 'United States', 'city': 'Phoenix'},
    }, rank: 1);

    expect(entry.id, 5);
    expect(entry.playerName, 'Emily Johnson');
    expect(entry.username, 'emilys');
    expect(entry.country, 'United States');
    expect(entry.avatarUrl, isNotNull);

    final quest = DailyQuest.fromJson({
      'id': 3,
      'todo': 'Match 3 gems in a row',
      'completed': false,
    });

    expect(quest.id, 3);
    expect(quest.title, 'Match 3 gems in a row');
    expect(quest.bonusStars, greaterThan(0));
  });
}
