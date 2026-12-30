class ScoreEntry {
  final int id;
  final int rank;
  final String playerName;
  final String username;
  final int score;
  final int highestLevel;
  final String? avatarUrl;
  final String country;
  final String? email;
  final String? city;
  final int? age;

  const ScoreEntry({
    this.id = 0,
    required this.rank,
    required this.playerName,
    this.username = '',
    required this.score,
    required this.highestLevel,
    this.avatarUrl,
    this.country = 'Türkiye',
    this.email,
    this.city,
    this.age,
  });

  factory ScoreEntry.fromDummyJson(
    Map<String, dynamic> json, {
    int rank = 1,
  }) {
    final int id = (json['id'] as num?)?.toInt() ?? 0;
    final String firstName = (json['firstName'] as String?)?.trim() ?? '';
    final String lastName = (json['lastName'] as String?)?.trim() ?? '';
    final String fullName = '$firstName $lastName'.trim();
    final String username = (json['username'] as String?)?.trim() ?? 'oyuncu_$id';
    final int age = (json['age'] as num?)?.toInt() ?? 20;

    final Map<String, dynamic>? address =
        json['address'] is Map<String, dynamic>
            ? json['address'] as Map<String, dynamic>
            : null;

    final int computedScore = ((id * 173 + age * 47) % 2400) + 900;
    final int computedLevel = (computedScore ~/ 550).clamp(1, 5);

    return ScoreEntry(
      id: id,
      rank: rank,
      playerName: fullName.isNotEmpty ? fullName : username,
      username: username,
      score: computedScore,
      highestLevel: computedLevel,
      avatarUrl: json['image'] as String?,
      country: (address?['country'] as String?)?.trim().isNotEmpty == true
          ? (address!['country'] as String).trim()
          : 'Bilinmiyor',
      city: (address?['city'] as String?)?.trim(),
      email: (json['email'] as String?)?.trim(),
      age: age,
    );
  }

  ScoreEntry copyWith({int? rank}) {
    return ScoreEntry(
      id: id,
      rank: rank ?? this.rank,
      playerName: playerName,
      username: username,
      score: score,
      highestLevel: highestLevel,
      avatarUrl: avatarUrl,
      country: country,
      email: email,
      city: city,
      age: age,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rank': rank,
      'playerName': playerName,
      'username': username,
      'score': score,
      'highestLevel': highestLevel,
      'avatarUrl': avatarUrl,
      'country': country,
      'email': email,
      'city': city,
      'age': age,
    };
  }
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

  factory MatchHistoryItem.fromJson(Map<String, dynamic> json) {
    return MatchHistoryItem(
      levelTitle: (json['levelTitle'] as String?) ?? 'Bilinmeyen Seviye',
      score: (json['score'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      dateText: (json['dateText'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'levelTitle': levelTitle,
      'score': score,
      'stars': stars,
      'dateText': dateText,
    };
  }
}
