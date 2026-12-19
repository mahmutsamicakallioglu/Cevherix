class LevelModel {
  final int id;
  final String title;
  final String subtitle;
  final int targetScore;
  final int maxMoves;
  final int bestScore;
  final int stars;
  final bool isUnlocked;

  const LevelModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.targetScore,
    required this.maxMoves,
    required this.bestScore,
    required this.stars,
    required this.isUnlocked,
  });
}