import 'package:flutter/material.dart';

import '../models/score_entry.dart';
import '../services/mock_data.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _searchQuery = '';
  bool _simulateError = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final List<ScoreEntry> filteredScores = MockData.leaderboard.where((entry) {
      return entry.playerName
          .toLowerCase()
          .contains(_searchQuery.trim().toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skor Tablosu'),
        actions: [
          IconButton(
            tooltip: _simulateError ? 'Listeyi Göster' : 'Hata Durumunu Test Et',
            icon: Icon(
              _simulateError ? Icons.cloud_done : Icons.wifi_off,
            ),
            onPressed: () {
              setState(() {
                _simulateError = !_simulateError;
              });
            },
          ),
          IconButton(
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _simulateError = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Skor tablosu güncellendi (örnek veri).'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: colorScheme.primaryContainer,
              child: ListTile(
                leading: Icon(
                  Icons.emoji_events,
                  color: colorScheme.onPrimaryContainer,
                ),
                title: Text(
                  MockData.dailyChallengeTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                subtitle: Text(
                  'Ödül: ${MockData.dailyChallengeReward}',
                  style: TextStyle(color: colorScheme.onPrimaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Oyuncu ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _simulateError
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Skor tablosu alınamadı. Bağlantıyı kontrol edin.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _simulateError = false;
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Tekrar Dene'),
                          ),
                        ],
                      ),
                    )
                  : filteredScores.isEmpty
                      ? const Center(
                          child: Text('Aramaya uygun oyuncu bulunamadı.'),
                        )
                      : ListView.builder(
                          itemCount: filteredScores.length,
                          itemBuilder: (context, index) {
                            final item = filteredScores[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: item.rank <= 3
                                      ? colorScheme.primary
                                      : colorScheme.secondaryContainer,
                                  foregroundColor: item.rank <= 3
                                      ? colorScheme.onPrimary
                                      : colorScheme.onSecondaryContainer,
                                  child: Text('${item.rank}'),
                                ),
                                title: Text(
                                  item.playerName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  'En Yüksek: Seviye ${item.highestLevel}',
                                ),
                                trailing: Text(
                                  '${item.score} puan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}