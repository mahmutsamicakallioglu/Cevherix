import 'package:flutter/material.dart';

import 'models/level_model.dart';
import 'screens/game_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/levels_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const CevherixApp());
}

class CevherixApp extends StatefulWidget {
  const CevherixApp({super.key});

  @override
  State<CevherixApp> createState() => _CevherixAppState();
}

class _CevherixAppState extends State<CevherixApp> {
  int _selectedIndex = 0;
  bool _isDarkMode = false;
  String _playerName = 'CevherUsta';

  void _openGame(BuildContext context, LevelModel level) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(level: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      LevelsScreen(
        playerName: _playerName,
        onStartGame: _openGame,
      ),
      const LeaderboardScreen(),
      SettingsScreen(
        initialPlayerName: _playerName,
        isDarkMode: _isDarkMode,
        onDarkModeChanged: (value) {
          setState(() {
            _isDarkMode = value;
          });
        },
        onPlayerNameChanged: (newName) {
          setState(() {
            _playerName = newName;
          });
        },
      ),
    ];

    return MaterialApp(
      title: 'Cevherix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E6B73),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E6B73),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Seviyeler',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(Icons.emoji_events),
              label: 'Skorlar',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Ayarlar',
            ),
          ],
        ),
      ),
    );
  }
}