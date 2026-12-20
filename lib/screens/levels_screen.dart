import 'package:flutter/material.dart';

import '../models/level_model.dart';
import '../services/mock_data.dart';
import '../widgets/level_card.dart';
import 'level_detail_screen.dart';

class LevelsScreen extends StatelessWidget {
  final String playerName;
  final void Function(BuildContext context, LevelModel level)? onStartGame;

  const LevelsScreen({
    super.key,
    this.playerName = 'CevherUsta',
    this.onStartGame,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final int totalStars = MockData.levels.fold<int>(
      0,
      (sum, level) => sum + level.stars,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cevherix'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: colorScheme.primaryContainer,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  child: const Icon(Icons.diamond),
                ),
                title: Text(
                  'Oyuncu: $playerName',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                subtitle: Text(
                  'Toplam Yıldız: $totalStars ★',
                  style: TextStyle(color: colorScheme.onPrimaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: MockData.levels.length,
                itemBuilder: (context, index) {
                  final level = MockData.levels[index];
                  return LevelCard(
                    level: level,
                    onTap: () {
                      if (!level.isUnlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Bu bölüm kilitli! Önceki bölümü tamamlayın.',
                            ),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LevelDetailScreen(
                            level: level,
                            onStartGame: onStartGame,
                          ),
                        ),
                      );
                    },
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