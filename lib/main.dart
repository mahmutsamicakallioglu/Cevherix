import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/level_model.dart';
import 'providers/game_state_provider.dart';
import 'providers/leaderboard_provider.dart';
import 'screens/game_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/levels_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const CevherixApp());
}

class CevherixApp extends StatelessWidget {
  const CevherixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<GameStateProvider>(
          create: (_) => GameStateProvider(),
        ),
        ChangeNotifierProvider<LeaderboardProvider>(
          create: (_) => LeaderboardProvider(),
        ),
      ],
      child: const _CevherixRoot(),
    );
  }
}

class _CevherixRoot extends StatefulWidget {
  const _CevherixRoot();

  @override
  State<_CevherixRoot> createState() => _CevherixRootState();
}

class _CevherixRootState extends State<_CevherixRoot> {
  int _selectedIndex = 0;

  void _openGame(BuildContext context, LevelModel level) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(level: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameStateProvider>();

    final List<Widget> pages = [
      LevelsScreen(
        playerName: gameState.playerName,
        onStartGame: _openGame,
      ),
      const LeaderboardScreen(),
      SettingsScreen(
        initialPlayerName: gameState.playerName,
        isDarkMode: gameState.isDarkMode,
        onDarkModeChanged: (value) =>
            context.read<GameStateProvider>().setDarkMode(value),
        onPlayerNameChanged: (newName) =>
            context.read<GameStateProvider>().updatePlayerName(newName),
      ),
    ];

    return MaterialApp(
      title: 'Cevherix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          primary: const Color(0xFFD81B60),
          secondary: const Color(0xFF00ACC1),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD81B60),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD81B60),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFFFFE4EE),
          indicatorColor: Color(0xFFF48FB1),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1128),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2D1947),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      themeMode: gameState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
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
              icon: Icon(Icons.leaderboard_outlined),
              selectedIcon: Icon(Icons.leaderboard),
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
