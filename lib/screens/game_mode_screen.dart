import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wordle_clone/logic/multiplayer_provider.dart';
import 'package:wordle_clone/logic/theme_provider.dart';
import 'package:wordle_clone/screens/lobby_screen.dart';
import 'package:wordle_clone/main.dart';
import 'package:url_launcher/url_launcher.dart';

/// Screen for selecting game mode (Single Player or Multiplayer)
class GameModeScreen extends StatefulWidget {
  const GameModeScreen({Key? key}) : super(key: key);

  @override
  State<GameModeScreen> createState() => _GameModeScreenState();
}

class _GameModeScreenState extends State<GameModeScreen> {
  @override
  void initState() {
    super.initState();
    // Check for deep link code after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDeepLink();
    });
  }

  void _checkDeepLink() {
    // Get the current URL
    final uri = Uri.base;
    final code = uri.queryParameters['code'];

    if (code != null && code.isNotEmpty) {
      // Navigate to Lobby and try to join
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LobbyScreen(initialJoinCode: code),
        ),
      );
    }
  }

  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://www.fourandahalfgiraffes.ca/');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Handle error silently or show a snackbar if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    final multiplayerProvider = context.watch<MultiplayerProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wordle Clone'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: themeProvider.themeMode == ThemeMode.dark
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
            onPressed: () {
              themeProvider.toggleTheme();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title
                const Text(
                  'Choose Game Mode',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Single Player Button
                _GameModeCard(
                  title: 'Single Player',
                  description: 'Play offline, solve the daily word',
                  icon: Icons.person,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WordleHome(
                          title: 'Single Player',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Multiplayer Button
                _GameModeCard(
                  title: 'Turn-Based Multiplayer',
                  description: 'Play with friends, take turns guessing',
                  icon: Icons.people,
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LobbyScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 48),

                // User info
                if (multiplayerProvider.currentPlayer != null)
                  Text(
                    'Playing as: ${multiplayerProvider.currentPlayer!.displayName}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),

                const SizedBox(height: 24),

                // Branding
                const Divider(),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _launchURL,
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/four_and_half_giraffes_logo.png',
                        height: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Another small project built with ❤️ by',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'James Perih @ Four and A Half Giraffes, Ltd.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Building Small, Useful Things for Your Business',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'www.fourandahalfgiraffes.ca',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blue[700],
                          decoration: TextDecoration.underline,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Card widget for game mode selection
class _GameModeCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GameModeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
