class ScoreEntry {
  final int rank;
  final String playerName;
  final int score;
  final int highestLevel;

  const ScoreEntry({
    required this.rank,
    required this.playerName,
    required this.score,
    required this.highestLevel,
  });
}

class MatchHistoryItem {
  final String levelTitle;
  final int score;
  final int stars;
  final String dateText;

  const MatchHistoryItem({
    required this.levelTitle,
    required this.score,
    required this.stars,
    required this.dateText,
  });
}