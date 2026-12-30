import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gem_type.dart';
import '../models/level_model.dart';
import '../providers/game_state_provider.dart';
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

  void _shuffleBoard() {
    if (_gameFinished || _movesLeft <= 1) return;
    setState(() {
      final flat = _board.expand((row) => row).toList()..shuffle(_random);
      for (int r = 0; r < 8; r++) {
        for (int c = 0; c < 8; c++) {
          _board[r][c] = flat[r * 8 + c];
        }
      }
      _selectedRow = null;
      _selectedCol = null;
      _movesLeft--;
    });
  }

  int _clearMatchesAndRefill() {
    int totalMatched = 0;
    const types = GemType.values;
    int pass = 0;

    while (pass < 15) {
      pass++;
      final Set<String> matchedKeys = <String>{};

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

    context.read<GameStateProvider>().recordMatchResult(
          level: widget.level,
          score: _score,
          stars: earnedStars,
        );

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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String playerName = context.watch<GameStateProvider>().playerName;
    final double progress = widget.level.targetScore > 0
        ? (_score / widget.level.targetScore).clamp(0.0, 1.0)
        : 0.0;

    final List<Color> bgColors = isDark
        ? const [Color(0xFF1A103D), Color(0xFF28194E), Color(0xFF1B2B4B)]
        : const [Color(0xFF29B6F6), Color(0xFF81D4FA), Color(0xFFF8BBD0)];

    final Color hudBg =
        isDark ? const Color(0xFF3A1D3D) : const Color(0xFFFFE4EE);
    final Color hudText =
        isDark ? const Color(0xFFFFC1E3) : const Color(0xFF6A1B4D);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level.title} • $playerName'),
        actions: [
          IconButton(
            tooltip: 'Tahtayı Karıştır (-1 Hamle)',
            onPressed: _shuffleBoard,
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: bgColors,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: hudBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFF06292),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CandyStat(
                          label: 'Skor',
                          value: '$_score',
                          textColor: hudText,
                        ),
                        _CandyStat(
                          label: 'Hedef',
                          value: '${widget.level.targetScore}',
                          textColor: hudText,
                        ),
                        _CandyStat(
                          label: 'Hamle',
                          value: '$_movesLeft',
                          textColor: hudText,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor: const Color(0xFF3E2753),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFFFCA28),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFFB300),
                          size: 22,
                        ),
                      ],
                    ),
                  ],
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
                        color: const Color(0xCC1E3A5F),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF90CAF9),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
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
                            isEvenCell: (row + col) % 2 == 0,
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.replay),
                      label: const Text(
                        'Yeniden Başlat',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFD81B60),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.exit_to_app),
                      label: const Text(
                        'Çık',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CandyStat extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;

  const _CandyStat({
    required this.label,
    required this.value,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );
  }
}