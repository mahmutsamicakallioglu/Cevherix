import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/score_entry.dart';
import '../providers/game_state_provider.dart';
import '../providers/leaderboard_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LeaderboardProvider>().ensureLoaded();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPlayerDetail(BuildContext context, ScoreEntry player) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _LeaderboardPlayerDetailView(initialPlayer: player),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final provider = context.watch<LeaderboardProvider>();
    final gameState = context.watch<GameStateProvider>();
    final visibleList = provider.visibleEntries(gameState.favoritePlayerIds);
    final quest = provider.dailyQuest;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Skor Tablosu'),
        actions: [
          IconButton(
            tooltip: 'Sunucudan Yenile',
            icon: const Icon(Icons.refresh),
            onPressed: provider.status == ApiLoadStatus.loading
                ? null
                : () => context.read<LeaderboardProvider>().refreshAll(),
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
                  quest != null
                      ? 'Günlük Görev: ${quest.title}'
                      : 'Günlük Görev yükleniyor...',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                subtitle: Text(
                  quest != null
                      ? 'Ödül: +${quest.bonusStars} Bonus Yıldız (DummyJSON API)'
                      : 'REST API üzerinden alınıyor',
                  style: TextStyle(color: colorScheme.onPrimaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Sunucuda oyuncu ara (örn: Emily, Michael)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context
                              .read<LeaderboardProvider>()
                              .onSearchChanged('');
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {});
                context.read<LeaderboardProvider>().onSearchChanged(value);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilterChip(
                  selected: provider.sortByScoreDesc,
                  avatar: Icon(
                    provider.sortByScoreDesc
                        ? Icons.trending_down
                        : Icons.sort_by_alpha,
                    size: 18,
                  ),
                  label: Text(
                    provider.sortByScoreDesc ? 'Puana Göre' : 'İsme Göre (A-Z)',
                  ),
                  onSelected: (_) =>
                      context.read<LeaderboardProvider>().toggleSortMode(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: provider.onlyFavorites,
                  avatar: Icon(
                    provider.onlyFavorites
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 18,
                  ),
                  label: Text('Favoriler (${gameState.favoritePlayersCount})'),
                  onSelected: (_) =>
                      context.read<LeaderboardProvider>().toggleOnlyFavorites(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _buildStateBody(
                context: context,
                provider: provider,
                gameState: gameState,
                visibleList: visibleList,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateBody({
    required BuildContext context,
    required LeaderboardProvider provider,
    required GameStateProvider gameState,
    required List<ScoreEntry> visibleList,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    if (provider.status == ApiLoadStatus.loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Oyuncu verileri REST API üzerinden yükleniyor...'),
          ],
        ),
      );
    }

    if (provider.status == ApiLoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 50, color: colorScheme.error),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ??
                    'Skor tablosu alınamadı. Bağlantınızı kontrol edin.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () =>
                    context.read<LeaderboardProvider>().refreshAll(),
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.status == ApiLoadStatus.empty || visibleList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: colorScheme.outline),
            const SizedBox(height: 10),
            Text(
              provider.onlyFavorites
                  ? 'Henüz favori rakip eklemediniz.'
                  : 'Aramaya uygun oyuncu bulunamadı.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: visibleList.length,
      itemBuilder: (context, index) {
        final item = visibleList[index];
        final isFav = gameState.isFavoritePlayer(item.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            onTap: () => _openPlayerDetail(context, item),
            leading: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: item.avatarUrl != null && item.avatarUrl!.isNotEmpty
                      ? Image.network(
                          item.avatarUrl!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => CircleAvatar(
                            radius: 22,
                            backgroundColor: colorScheme.secondaryContainer,
                            child: Text('${item.rank}'),
                          ),
                        )
                      : CircleAvatar(
                          radius: 22,
                          backgroundColor: colorScheme.secondaryContainer,
                          child: Text('${item.rank}'),
                        ),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: item.rank <= 3
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '#${item.rank}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: item.rank <= 3
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            title: Text(
              item.playerName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Seviye ${item.highestLevel} • ${item.country}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${item.score} p',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                IconButton(
                  tooltip: isFav ? 'Favoriden Çıkar' : 'Favoriye Ekle',
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.pink : colorScheme.outline,
                    size: 20,
                  ),
                  onPressed: () =>
                      context.read<GameStateProvider>().toggleFavoritePlayer(
                            item.id,
                          ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LeaderboardPlayerDetailView extends StatefulWidget {
  final ScoreEntry initialPlayer;

  const _LeaderboardPlayerDetailView({required this.initialPlayer});

  @override
  State<_LeaderboardPlayerDetailView> createState() =>
      _LeaderboardPlayerDetailViewState();
}

class _LeaderboardPlayerDetailViewState
    extends State<_LeaderboardPlayerDetailView> {
  late Future<ScoreEntry> _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    _detailFuture = context
        .read<LeaderboardProvider>()
        .fetchPlayerDetail(widget.initialPlayer.id);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.initialPlayer.playerName)),
      body: FutureBuilder<ScoreEntry>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                    const SizedBox(height: 12),
                    Text(snapshot.error.toString(), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => setState(_loadDetail),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          final player = (snapshot.data ?? widget.initialPlayer).copyWith(
            rank: widget.initialPlayer.rank,
          );

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (player.avatarUrl != null &&
                            player.avatarUrl!.isNotEmpty)
                          ClipOval(
                            child: Image.network(
                              player.avatarUrl!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.person, size: 64),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Text(
                          player.playerName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('@${player.username} • ${player.country}'),
                        const SizedBox(height: 8),
                        Text(
                          '#${player.rank} • ${player.score} puan • Seviye ${player.highestLevel}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                if (player.email != null && player.email!.isNotEmpty)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('E-posta (API Detay Verisi)'),
                      subtitle: Text(player.email!),
                    ),
                  ),
                const Spacer(),
                Consumer<GameStateProvider>(
                  builder: (context, gameState, _) {
                    final isFav = gameState.isFavoritePlayer(player.id);
                    return ElevatedButton.icon(
                      onPressed: () => gameState.toggleFavoritePlayer(player.id),
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        isFav
                            ? 'Favori Rakiplerden Çıkar'
                            : 'Favori Rakip Olarak Ekle',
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