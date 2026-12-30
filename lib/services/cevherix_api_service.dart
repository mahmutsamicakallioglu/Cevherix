import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/daily_quest.dart';
import '../models/score_entry.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class CevherixApiService {
  static const String baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  CevherixApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET /users?limit=15 — Global liderlik tablosu oyuncularini getirir.
  Future<List<ScoreEntry>> fetchLeaderboard({int limit = 15}) async {
    final uri = Uri.https('dummyjson.com', '/users', {'limit': '$limit'});
    final data = await _getJsonMap(uri);

    final rawUsers = data['users'];
    if (rawUsers is! List) {
      throw const ApiException('Sunucudan beklenen oyuncu listesi alınamadı.');
    }

    final List<ScoreEntry> entries = rawUsers
        .whereType<Map<String, dynamic>>()
        .map((item) => ScoreEntry.fromDummyJson(item))
        .toList();

    entries.sort((a, b) => b.score.compareTo(a.score));

    return List<ScoreEntry>.generate(
      entries.length,
      (index) => entries[index].copyWith(rank: index + 1),
    );
  }

  /// GET /users/search?q={query} — Sunucu tarafli oyuncu aramasi yapar.
  Future<List<ScoreEntry>> searchPlayers(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return fetchLeaderboard();
    }

    final uri = Uri.https('dummyjson.com', '/users/search', {'q': trimmed});
    final data = await _getJsonMap(uri);

    final rawUsers = data['users'];
    if (rawUsers is! List) {
      return const [];
    }

    final List<ScoreEntry> entries = rawUsers
        .whereType<Map<String, dynamic>>()
        .map((item) => ScoreEntry.fromDummyJson(item))
        .toList();

    entries.sort((a, b) => b.score.compareTo(a.score));

    return List<ScoreEntry>.generate(
      entries.length,
      (index) => entries[index].copyWith(rank: index + 1),
    );
  }

  /// GET /users/{id} — Secilen oyuncunun detay profilini getirir.
  Future<ScoreEntry> fetchPlayerDetail(int userId) async {
    final uri = Uri.https('dummyjson.com', '/users/$userId');
    final data = await _getJsonMap(uri);
    return ScoreEntry.fromDummyJson(data, rank: 1);
  }

  /// GET /todos/random — Gunluk gorev verisini getirir.
  Future<DailyQuest> fetchDailyQuest() async {
    final uri = Uri.https('dummyjson.com', '/todos/random');
    final data = await _getJsonMap(uri);
    return DailyQuest.fromJson(data);
  }

  /// GET /http/503 — Hata ve Tekrar Dene akisini gercek HTTP 503 yaniti ile dogrular.
  Future<void> triggerServerErrorCheck() async {
    final uri = Uri.https('dummyjson.com', '/http/503');
    await _getJsonMap(uri);
  }

  Future<Map<String, dynamic>> _getJsonMap(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        throw const ApiException('Sunucu yanıtı geçerli bir JSON nesnesi değil.');
      }

      if (response.statusCode == 404) {
        throw const ApiException(
          'İstenen kayıt sunucuda bulunamadı (404).',
          statusCode: 404,
        );
      }

      if (response.statusCode >= 500) {
        throw ApiException(
          'Sunucu şu anda yanıt veremiyor (${response.statusCode}). Lütfen daha sonra tekrar deneyin.',
          statusCode: response.statusCode,
        );
      }

      throw ApiException(
        'Sunucudan beklenmeyen bir yanıt alındı (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw const ApiException(
        'Bağlantı zaman aşımına uğradı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edin.',
      );
    } on FormatException {
      throw const ApiException(
        'Sunucudan gelen veri çözümlenemedi. Lütfen tekrar deneyin.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Beklenmeyen bir ağ hatası oluştu. Lütfen tekrar deneyin.',
      );
    }
  }
}
