import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_state_provider.dart';

class SettingsScreen extends StatefulWidget {
  final String initialPlayerName;
  final bool isDarkMode;
  final ValueChanged<bool>? onDarkModeChanged;
  final ValueChanged<String>? onPlayerNameChanged;

  const SettingsScreen({
    super.key,
    this.initialPlayerName = 'CevherUsta',
    this.isDarkMode = false,
    this.onDarkModeChanged,
    this.onPlayerNameChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final currentName = context.read<GameStateProvider>().playerName;
    _nameController = TextEditingController(text: currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveName() {
    if (_formKey.currentState?.validate() ?? false) {
      final newName = _nameController.text.trim();
      context.read<GameStateProvider>().updatePlayerName(newName);
      widget.onPlayerNameChanged?.call(newName);
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Oyuncu adı güncellendi: $newName')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final gameState = context.watch<GameStateProvider>();
    final matches = gameState.recentMatches;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar ve Geçmiş'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Oyuncu Adı',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 2) {
                          return 'En az 2 karakter girin';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveName,
                      child: const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Ses Efektleri'),
                    subtitle: const Text('Eşleşme ve buton sesleri'),
                    secondary: const Icon(Icons.volume_up),
                    value: gameState.soundEnabled,
                    onChanged: (value) =>
                        context.read<GameStateProvider>().setSoundEnabled(value),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Karanlık Mod'),
                    subtitle: const Text('Uygulama temasını değiştir'),
                    secondary: const Icon(Icons.dark_mode),
                    value: gameState.isDarkMode,
                    onChanged: (value) {
                      context.read<GameStateProvider>().setDarkMode(value);
                      widget.onDarkModeChanged?.call(value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Son Oyunlarım (${matches.length} Kayıt)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            ...matches.map((match) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.secondaryContainer,
                    foregroundColor: colorScheme.onSecondaryContainer,
                    child: const Icon(Icons.history),
                  ),
                  title: Text(match.levelTitle),
                  subtitle: Text(match.dateText),
                  trailing: Text(
                    '${match.score} puan • ${match.stars} ★',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}