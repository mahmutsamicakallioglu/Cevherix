import 'dart:math';

import 'package:flutter/material.dart';

import '../models/gem_type.dart';
import '../models/level_model.dart';
import '../services/mock_data.dart';
import '../widgets/gem_tile.dart';

class GameScreen extends StatefulWidget {
  final LevelModel level;

  const GameScreen({
    super.key,
    required this.level,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  late List<List<GemType>> _board;
  int? _selectedRow;
  int? _selectedCol;
  late int _score;
  late int _movesLeft;
  bool _gameFinished = false;

  @override
  void initState() {
    super.initState();
    _startNewGame(notify: false);
  }

  void _startNewGame({bool notify = true}) {
    final freshBoard = MockData.createSampleBoard()
        .map((row) => List<GemType>.from(row))
        .toList();

    // Baslangicta test icin hazir 3lu eslesme firsatlari
    freshBoard[2][1] = GemType.ruby;
    freshBoard[2][2] = GemType.ruby;
    freshBoard[3][3] = GemType.ruby;
    freshBoard[4][4] = GemType.emerald;
    freshBoard[5][4] = GemType.emerald;
    freshBoard[6][5] = GemType.emerald;

    void applyReset() {
      _board = freshBoard;
      _selectedRow = null;
      _selectedCol = null;
      _score = 0;
      _movesLeft = widget.level.maxMoves;
      _gameFinished = false;
    }

    if (notify) {
      setState(applyReset);
    } else {
      applyReset();
    }
  }

  int _clearMatchesAndRefill() {
    int totalMatched = 0;
    const types = GemType.values;
    int pass = 0;

    while (pass < 15) {
      pass++;
      final Set<String> matchedKeys = <String>{};

      // Yatay 3+ eslesme kontrolu
      for (int r = 0; r < 8; r++) {
        int c = 0;
        while (c < 8) {
          final current = _board[r][c];
          int end = c + 1;
          while (end < 8 && _board[r][end] == current) {
            end++;
          }
          if (end - c >= 3) {
            for (int k = c; k < end; k++) {
              matchedKeys.add('$r,$k');
            }
          }
          c = end;
        }
      }

      // Dikey 3+ eslesme kontrolu
      for (int c = 0; c < 8; c++) {
        int r = 0;
        while (r < 8) {
          final current = _board[r][c];
          int end = r + 1;
          while (end < 8 && _board[end][c] == current) {
            end++;
          }
          if (end - r >= 3) {
            for (int k = r; k < end; k++) {
              matchedKeys.add('$k,$c');
            }
          }
          r = end;
        }
      }

      if (matchedKeys.isEmpty) {
        break;
      }

      totalMatched += matchedKeys.length;

      // Eslesenleri temizle, usttekileri kaydir ve yeni tas uret
      for (int c = 0; c < 8; c++) {
        final List<GemType> remaining = <GemType>[];
        for (int r = 0; r < 8; r++) {
          if (!matchedKeys.contains('$r,$c')) {
            remaining.add(_board[r][c]);
          }
        }
        final int missing = 8 - remaining.length;
        final List<GemType> newGems = List.generate(
          missing,
          (_) => types[_random.nextInt(types.length)],
        );
        final List<GemType> column = [...newGems, ...remaining];
        for (int r = 0; r < 8; r++) {
          _board[r][c] = column[r];
        }
      }
    }

    return totalMatched;
  }

  void _onTileTap(int row, int col) {
    if (_gameFinished) return;

    if (_selectedRow == null || _selectedCol == null) {
      setState(() {
        _selectedRow = row;
        _selectedCol = col;
      });
      return;
    }

    final int prevRow = _selectedRow!;
    final int prevCol = _selectedCol!;

    if (prevRow == row && prevCol == col) {
      setState(() {
        _selectedRow = null;
        _selectedCol = null;
      });
      return;
    }

    final bool isAdjacent = (row - prevRow).abs() + (col - prevCol).abs() == 1;
    if (!isAdjacent) {
      setState(() {
        _selectedRow = row;
        _selectedCol = col;
      });
      return;
    }

    setState(() {
      final temp = _board[prevRow][prevCol];
      _board[prevRow][prevCol] = _board[row][col];
      _board[row][col] = temp;
      _selectedRow = null;
      _selectedCol = null;
      _movesLeft--;

      final int matchedCount = _clearMatchesAndRefill();
      if (matchedCount > 0) {
        _score += matchedCount * 40;
      }

      if (_score >= widget.level.targetScore || _movesLeft <= 0) {
        _gameFinished = true;
      }
    });

    if (_gameFinished) {
      _showResultDialog();
    }
  }

  void _showResultDialog() {
    final bool won = _score >= widget.level.targetScore;
    final int earnedStars = !won
        ? 0
        : (_score >= widget.level.targetScore * 1.5
            ? 3
            : (_score >= widget.level.targetScore * 1.2 ? 2 : 1));

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(won ? 'Tebrikler, Kazandınız!' : 'Hamle Bitti'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bölüm: ${widget.level.title}'),
              const SizedBox(height: 6),
              Text('Skorunuz: $_score / ${widget.level.targetScore}'),
              const SizedBox(height: 6),
              Text('Kazanılan Yıldız: $earnedStars ★'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Bölümden Çık'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _startNewGame();
              },
              child: const Text('Tekrar Oyna'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final double progress = widget.level.targetScore > 0
        ? (_score / widget.level.targetScore).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.level.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatItem(label: 'Skor', value: '$_score'),
                        _StatItem(
                          label: 'Hedef',
                          value: '${widget.level.targetScore}',
                        ),
                        _StatItem(label: 'Hamle', value: '$_movesLeft'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 64,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 8,
                      ),
                      itemBuilder: (context, index) {
                        final int row = index ~/ 8;
                        final int col = index % 8;
                        final bool isSelected =
                            _selectedRow == row && _selectedCol == col;
                        return GemTile(
                          gem: _board[row][col],
                          isSelected: isSelected,
                          onTap: () => _onTileTap(row, col),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startNewGame,
                    icon: const Icon(Icons.replay),
                    label: const Text('Yeniden Başlat'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Çık'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}