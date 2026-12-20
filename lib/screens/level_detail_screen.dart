import 'package:flutter/material.dart';

import '../models/gem_type.dart';
import '../models/level_model.dart';

class LevelDetailScreen extends StatelessWidget {
  final LevelModel level;
  final void Function(BuildContext context, LevelModel level)? onStartGame;

  const LevelDetailScreen({
    super.key,
    required this.level,
    this.onStartGame,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const previewGems = [
      GemType.ruby,
      GemType.sapphire,
      GemType.emerald,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(level.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: previewGems.map((gem) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: gem.lightColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: gem.color, width: 1.5),
                        ),
                        child: Icon(gem.icon, color: gem.color, size: 28),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    level.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    level.subtitle,
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _DetailInfoTile(
              icon: Icons.flag,
              label: 'Hedef Puan',
              value: '${level.targetScore} puan',
            ),
            const SizedBox(height: 10),
            _DetailInfoTile(
              icon: Icons.swap_horiz,
              label: 'Hamle Sınırı',
              value: '${level.maxMoves} hamle',
            ),
            const SizedBox(height: 10),
            _DetailInfoTile(
              icon: Icons.emoji_events,
              label: 'Kişisel Rekor',
              value: level.bestScore > 0
                  ? '${level.bestScore} puan (${level.stars} ★)'
                  : 'Henüz oynanmadı',
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                if (onStartGame != null) {
                  onStartGame!(context, level);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Oyun ekranı son birleştirmede bağlanacaktır.',
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text(
                'Oyuna Başla',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Seviyelere Dön'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}