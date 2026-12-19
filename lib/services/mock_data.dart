import '../models/gem_type.dart';
import '../models/level_model.dart';
import '../models/score_entry.dart';

class MockData {
  static const String dailyChallengeTitle =
      'Günlük Görev: Tek oyunda 1000 puana ulaş';
  static const String dailyChallengeReward = '+50 Bonus Yıldız';

  static const List<LevelModel> levels = [
    LevelModel(
      id: 1,
      title: 'Seviye 1 - Başlangıç',
      subtitle: 'İlk cevher eşleştirmelerini tamamla',
      targetScore: 500,
      maxMoves: 15,
      bestScore: 620,
      stars: 3,
      isUnlocked: true,
    ),
    LevelModel(
      id: 2,
      title: 'Seviye 2 - Kristal Mağara',
      subtitle: 'Safir ve zümrüt komboları yakala',
      targetScore: 900,
      maxMoves: 18,
      bestScore: 890,
      stars: 2,
      isUnlocked: true,
    ),
    LevelModel(
      id: 3,
      title: 'Seviye 3 - Elmas Vadisi',
      subtitle: 'Daha az hamlede yüksek skor topla',
      targetScore: 1400,
      maxMoves: 20,
      bestScore: 1120,
      stars: 1,
      isUnlocked: true,
    ),
    LevelModel(
      id: 4,
      title: 'Seviye 4 - Yakut Kalesi',
      subtitle: 'Usta eşleştirme mücadelesi',
      targetScore: 2000,
      maxMoves: 22,
      bestScore: 0,
      stars: 0,
      isUnlocked: false,
    ),
    LevelModel(
      id: 5,
      title: 'Seviye 5 - Ametist Zirvesi',
      subtitle: 'Bölüm sonu büyük meydan okuma',
      targetScore: 2800,
      maxMoves: 25,
      bestScore: 0,
      stars: 0,
      isUnlocked: false,
    ),
  ];

  static const List<ScoreEntry> leaderboard = [
    ScoreEntry(rank: 1, playerName: 'Elif K.', score: 2450, highestLevel: 5),
    ScoreEntry(rank: 2, playerName: 'Kerem A.', score: 2180, highestLevel: 4),
    ScoreEntry(rank: 3, playerName: 'Zeynep T.', score: 1890, highestLevel: 4),
    ScoreEntry(rank: 4, playerName: 'CevherUsta', score: 1620, highestLevel: 3),
    ScoreEntry(rank: 5, playerName: 'Mert Y.', score: 1410, highestLevel: 3),
    ScoreEntry(rank: 6, playerName: 'Ayşe D.', score: 1190, highestLevel: 2),
  ];

  static const List<MatchHistoryItem> recentMatches = [
    MatchHistoryItem(
      levelTitle: 'Seviye 1 - Başlangıç',
      score: 620,
      stars: 3,
      dateText: 'Bugün, 14:20',
    ),
    MatchHistoryItem(
      levelTitle: 'Seviye 2 - Kristal Mağara',
      score: 890,
      stars: 2,
      dateText: 'Dün, 20:15',
    ),
    MatchHistoryItem(
      levelTitle: 'Seviye 3 - Elmas Vadisi',
      score: 1120,
      stars: 1,
      dateText: '17.12.2026',
    ),
  ];

  static List<List<GemType>> createSampleBoard() {
    const types = GemType.values;
    return List.generate(8, (row) {
      return List.generate(8, (col) {
        final index = (row * 3 + col * 2 + (row % 2)) % types.length;
        return types[index];
      });
    });
  }
}