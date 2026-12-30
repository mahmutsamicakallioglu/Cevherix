import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/daily_quest.dart';
import '../models/score_entry.dart';
import '../services/cevherix_api_service.dart';

enum ApiLoadStatus { loading, success, empty, error }

class LeaderboardProvider extends ChangeNotifier {
  final CevherixApiService _apiService;

  LeaderboardProvider({CevherixApiService? apiService})
      : _apiService = apiService ?? CevherixApiService();

  ApiLoadStatus _status = ApiLoadStatus.loading;
  List<ScoreEntry> _entries = const [];
  DailyQuest? _dailyQuest;
  String? _errorMessage;
  String _searchQuery = '';
  bool _sortByScoreDesc = true;
  bool _onlyFavorites = false;
  bool _initialized = false;
  Timer? _debounce;

  ApiLoadStatus get status => _status;
  List<ScoreEntry> get entries => List.unmodifiable(_entries);
  DailyQuest? get dailyQuest => _dailyQuest;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get sortByScoreDesc => _sortByScoreDesc;
  bool get onlyFavorites => _onlyFavorites;

  List<ScoreEntry> visibleEntries(Set<int> favoriteIds) {
    final List<ScoreEntry> list = _onlyFavorites
        ? _entries.where((e) => favoriteIds.contains(e.id)).toList()
        : List<ScoreEntry>.from(_entries);

    list.sort((a, b) => _sortByScoreDesc
        ? b.score.compareTo(a.score)
        : a.playerName.toLowerCase().compareTo(b.playerName.toLowerCase()));
    return list;
  }

  Future<void> ensureLoaded() async {
    if (_initialized) return;
    _initialized = true;
    await refreshAll();
  }

  Future<void> refreshAll() async {
    _status = ApiLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _searchQuery.trim().isEmpty
            ? _apiService.fetchLeaderboard()
            : _apiService.searchPlayers(_searchQuery),
        _apiService.fetchDailyQuest().catchError((_) => DailyQuest(
              id: 1,
              title: 'Tek oyunda hedef skoru geç ve 3 yıldız kazan',
              completed: false,
              bonusStars: 30,
            )),
      ]);

      final fetchedEntries = results[0] as List<ScoreEntry>;
      _dailyQuest = results[1] as DailyQuest;
      _entries = fetchedEntries;
      _status = fetchedEntries.isEmpty
          ? ApiLoadStatus.empty
          : ApiLoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ApiLoadStatus.error;
    } catch (_) {
      _errorMessage = 'Skor tablosu yüklenirken beklenmeyen bir hata oluştu.';
      _status = ApiLoadStatus.error;
    }

    notifyListeners();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _executeSearch(query);
    });
  }

  Future<void> _executeSearch(String query) async {
    _status = ApiLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = query.trim().isEmpty
          ? await _apiService.fetchLeaderboard()
          : await _apiService.searchPlayers(query);
      _entries = results;
      _status = results.isEmpty ? ApiLoadStatus.empty : ApiLoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ApiLoadStatus.error;
    } catch (_) {
      _errorMessage = 'Arama sırasında bir hata oluştu.';
      _status = ApiLoadStatus.error;
    }

    notifyListeners();
  }

  void toggleSortMode() {
    _sortByScoreDesc = !_sortByScoreDesc;
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  Future<ScoreEntry> fetchPlayerDetail(int userId) {
    return _apiService.fetchPlayerDetail(userId);
  }

  Future<void> testHttp503Error() async {
    _status = ApiLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _apiService.triggerServerErrorCheck();
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ApiLoadStatus.error;
    } catch (_) {
      _errorMessage = 'Sunucu hata testi sırasında bağlantı hatası oluştu.';
      _status = ApiLoadStatus.error;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
