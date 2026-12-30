import 'package:flutter/material.dart';

import '../models/level_model.dart';
import '../models/score_entry.dart';
import '../services/mock_data.dart';

class GameStateProvider extends ChangeNotifier {
  String _playerName = 'CevherUsta';
  bool _isDarkMode = false;
  bool _soundEnabled = true;

  final List<LevelModel> _levels = List<LevelModel>.from(MockData.levels);
  final List<MatchHistoryItem> _recentMatches =
      List<MatchHistoryItem>.from(MockData.recentMatches);
  final Set<int> _favoritePlayerIds = <int>{};

  String get playerName => _playerName;
  bool get isDarkMode => _isDarkMode;
  bool get soundEnabled => _soundEnabled;
  List<LevelModel> get levels => List.unmodifiable(_levels);
  List<MatchHistoryItem> get recentMatches => List.unmodifiable(_recentMatches);
  Set<int> get favoritePlayerIds => Set.unmodifiable(_favoritePlayerIds);
  int get favoritePlayersCount => _favoritePlayerIds.length;

  int get totalStars => _levels.fold<int>(0, (sum, level) => sum + level.stars);

  LevelModel levelById(int id) {
    return _levels.firstWhere(
      (level) => level.id == id,
      orElse: () => _levels.first,
    );
  }

  bool isFavoritePlayer(int playerId) => _favoritePlayerIds.contains(playerId);

  void toggleFavoritePlayer(int playerId) {
    if (_favoritePlayerIds.contains(playerId)) {
      _favoritePlayerIds.remove(playerId);
    } else {
      _favoritePlayerIds.add(playerId);
    }
    notifyListeners();
  }

  void updatePlayerName(String newName) {
    final trimmed = newName.trim();
    if (trimmed.length < 2 || trimmed == _playerName) return;
    _playerName = trimmed;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setSoundEnabled(bool value) {
    if (_soundEnabled == value) return;
    _soundEnabled = value;
    notifyListeners();
  }

  void recordMatchResult({
    required LevelModel level,
    required int score,
    required int stars,
  }) {
    final index = _levels.indexWhere((item) => item.id == level.id);
    if (index != -1) {
      final current = _levels[index];
      _levels[index] = current.copyWith(
        bestScore: score > current.bestScore ? score : current.bestScore,
        stars: stars > current.stars ? stars : current.stars,
      );

      if (score >= current.targetScore && index + 1 < _levels.length) {
        _levels[index + 1] = _levels[index + 1].copyWith(isUnlocked: true);
      }
    }

    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _recentMatches.insert(
      0,
      MatchHistoryItem(
        levelTitle: level.title,
        score: score,
        stars: stars,
        dateText: 'Bugün, $hh:$mm',
      ),
    );
    notifyListeners();
  }
}
