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

  LevelModel copyWith({
    int? id,
    String? title,
    String? subtitle,
    int? targetScore,
    int? maxMoves,
    int? bestScore,
    int? stars,
    bool? isUnlocked,
  }) {
    return LevelModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      targetScore: targetScore ?? this.targetScore,
      maxMoves: maxMoves ?? this.maxMoves,
      bestScore: bestScore ?? this.bestScore,
      stars: stars ?? this.stars,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}
