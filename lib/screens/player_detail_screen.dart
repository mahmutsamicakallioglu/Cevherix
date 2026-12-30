import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/score_entry.dart';
import '../providers/game_state_provider.dart';
import '../providers/leaderboard_provider.dart';
import '../widgets/api_state_widgets.dart';

class PlayerDetailScreen extends StatefulWidget {
  final ScoreEntry initialPlayer;

  const PlayerDetailScreen({
    super.key,
    required this.initialPlayer,
  });

  @override
  State<PlayerDetailScreen> createState() => _PlayerDetailScreenState();
}

class _PlayerDetailScreenState extends State<PlayerDetailScreen> {
  late Future<ScoreEntry> _playerFuture;

  @override
  void initState() {
    super.initState();
    _loadPlayerDetail();
  }

  void _loadPlayerDetail() {
    if (widget.initialPlayer.id <= 0) {
      _playerFuture = Future<ScoreEntry>.value(widget.initialPlayer);
    } else {
      _playerFuture = context
          .read<LeaderboardProvider>()
          .fetchPlayerDetail(widget.initialPlayer.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialPlayer.playerName),
      ),
      body: FutureBuilder<ScoreEntry>(
        future: _playerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ApiLoadingWidget(
              message: 'Oyuncu profili sunucudan alınıyor...',
            );
          }

          if (snapshot.hasError) {
            return ApiErrorRetryWidget(
              message: snapshot.error.toString(),
              onRetry: () {
                setState(_loadPlayerDetail);
              },
            );
          }

          final player = (snapshot.data ?? widget.initialPlayer).copyWith(
            rank: widget.initialPlayer.rank,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      ClipOval(
                        child: player.avatarUrl != null &&
                                player.avatarUrl!.isNotEmpty
                            ? Image.network(
                                player.avatarUrl!,
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => CircleAvatar(
                                  radius: 44,
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: colorScheme.onPrimary,
                                  child: const Icon(Icons.person, size: 42),
                                ),
                              )
                            : CircleAvatar(
                                radius: 44,
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                                child: const Icon(Icons.person, size: 42),
                              ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        player.playerName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      if (player.username.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '@${player.username}',
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _InfoTile(
                  icon: Icons.leaderboard,
                  label: 'Sıralama ve Puan',
                  value: '#${player.rank} • ${player.score} puan',
                ),
                const SizedBox(height: 8),
                _InfoTile(
                  icon: Icons.military_tech,
                  label: 'En Yüksek Seviye',
                  value: 'Seviye ${player.highestLevel}',
                ),
                const SizedBox(height: 8),
                _InfoTile(
                  icon: Icons.public,
                  label: 'Konum',
                  value: player.city != null && player.city!.isNotEmpty
                      ? '${player.city}, ${player.country}'
                      : player.country,
                ),
                if (player.email != null && player.email!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _InfoTile(
                    icon: Icons.alternate_email,
                    label: 'İletişim',
                    value: player.email!,
                  ),
                ],
                const SizedBox(height: 20),
                Consumer<GameStateProvider>(
                  builder: (context, gameState, _) {
                    final isFav = gameState.isFavoritePlayer(player.id);
                    return ElevatedButton.icon(
                      onPressed: () {
                        gameState.toggleFavoritePlayer(player.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isFav
                                  ? '${player.playerName} favori rakiplerden çıkarıldı.'
                                  : '${player.playerName} favori rakiplere eklendi!',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor:
                            isFav ? colorScheme.secondary : colorScheme.primary,
                      ),
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        isFav
                            ? 'Favori Rakiplerden Çıkar'
                            : 'Favori Rakip Olarak Ekle',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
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
        trailing: Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}