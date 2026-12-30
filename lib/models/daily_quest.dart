class DailyQuest {
  final int id;
  final String title;
  final bool completed;
  final int bonusStars;

  const DailyQuest({
    required this.id,
    required this.title,
    required this.completed,
    required this.bonusStars,
  });

  factory DailyQuest.fromJson(Map<String, dynamic> json) {
    final int id = (json['id'] as num?)?.toInt() ?? 1;
    final String todoText =
        (json['todo'] as String?)?.trim() ?? 'Günlük eşleştirme görevini tamamla';
    final bool completed = (json['completed'] as bool?) ?? false;
    final int bonus = ((id % 5) + 1) * 15;

    return DailyQuest(
      id: id,
      title: todoText,
      completed: completed,
      bonusStars: bonus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'todo': title,
      'completed': completed,
      'bonusStars': bonusStars,
    };
  }
}
