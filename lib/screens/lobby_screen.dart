import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wordle_clone/logic/multiplayer_provider.dart';
import 'package:wordle_clone/models/game_session.dart';
import 'package:wordle_clone/screens/multiplayer_game_screen.dart';
import 'package:wordle_clone/services/name_generator_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Lobby screen for turn-based multiplayer games
class LobbyScreen extends StatefulWidget {
  final String? initialJoinCode;

  const LobbyScreen({
    Key? key,
    this.initialJoinCode,
  }) : super(key: key);

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final TextEditingController _joinCodeController = TextEditingController();
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialJoinCode != null) {
      _joinCodeController.text = widget.initialJoinCode!;
      // Auto-join after build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _joinGame(context, widget.initialJoinCode!);
      });
    }
  }

  @override
  void dispose() {
    _joinCodeController.dispose();
    super.dispose();
  }

  Future<void> _createGame(BuildContext context,
      {bool isPrivate = false}) async {
    setState(() => _isCreating = true);

    final multiplayerProvider = context.read<MultiplayerProvider>();
    final success = await multiplayerProvider.createGame(isPrivate: isPrivate);

    setState(() => _isCreating = false);

    if (success && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MultiplayerGameScreen(),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(multiplayerProvider.error ?? 'Failed to create game')),
      );
    }
  }

  Future<void> _joinGame(BuildContext context, String joinCode) async {
    if (joinCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a join code')),
      );
      return;
    }

    final multiplayerProvider = context.read<MultiplayerProvider>();
    final success = await multiplayerProvider.joinGameByCode(joinCode);

    if (success && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MultiplayerGameScreen(),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(multiplayerProvider.error ?? 'Failed to join game')),
      );
    }
  }

  Future<void> _joinExistingGame(BuildContext context, GameSession game) async {
    final multiplayerProvider = context.read<MultiplayerProvider>();
    final success = await multiplayerProvider.joinGame(game.id);

    if (success && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MultiplayerGameScreen(),
        ),
      );
    }
  }

  Future<void> _showEditNameDialog(BuildContext context) async {
    final provider = context.read<MultiplayerProvider>();
    final currentName = await provider.getCurrentUserName();
    final controller = TextEditingController(text: currentName);

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                hintText: 'Enter your name',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                controller.text = NameGeneratorService.generate();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Randomize Wacky Name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await provider.updateUserName(controller.text);
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {}); // Refresh UI
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final multiplayerProvider = context.watch<MultiplayerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiplayer Lobby'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Player Profile Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Playing as:',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 4),
                              FutureBuilder<String>(
                                future:
                                    multiplayerProvider.getCurrentUserName(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Text(
                                      snapshot.data!,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }
                                  return const Text('Loading...');
                                },
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showEditNameDialog(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Create Game Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create New Game',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isCreating
                              ? null
                              : () => _createGame(context, isPrivate: true),
                          icon: const Icon(Icons.add),
                          label: const Text('Create Private Game'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Join Game Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Join Game',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _joinCodeController,
                          decoration: const InputDecoration(
                            labelText: 'Enter Join Code',
                            border: OutlineInputBorder(),
                            hintText: 'ABC123',
                          ),
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            UpperCaseTextFormatter(),
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _joinGame(context, _joinCodeController.text),
                          icon: const Icon(Icons.login),
                          label: const Text('Join Game'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Active Games Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Active Games',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (multiplayerProvider.activeGames.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text(
                              'No active games. Create or join a game to get started!',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          ...multiplayerProvider.activeGames.map((game) {
                            return _GameListTile(
                              game: game,
                              onTap: () => _joinExistingGame(context, game),
                            );
                          }).toList(),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Branding
                const Divider(),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final Uri url =
                        Uri.parse('https://www.fourandahalfgiraffes.ca/');
                    if (!await launchUrl(url,
                        mode: LaunchMode.externalApplication)) {
                      // Handle error silently
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/four_and_half_giraffes_logo.png',
                        height: 24,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Another small project built with ❤️ by',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'James Perih @ Four and A Half Giraffes, Ltd.',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'www.fourandahalfgiraffes.ca',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue[700],
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (_isCreating || multiplayerProvider.isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}

/// List tile for displaying a game session
class _GameListTile extends StatelessWidget {
  final GameSession game;
  final VoidCallback onTap;

  const _GameListTile({
    required this.game,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = game.status == GameStatus.waiting
        ? Colors.orange
        : game.status == GameStatus.active
            ? Colors.green
            : Colors.grey;

    final statusText = game.status == GameStatus.waiting
        ? 'Waiting for players'
        : game.status == GameStatus.active
            ? 'In progress'
            : 'Completed';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: game.status != GameStatus.completed ? onTap : null,
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: Text(
            '${game.players.length}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          game.joinCode != null
              ? 'Code: ${game.joinCode}'
              : 'Game ${game.id.substring(0, 8)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(statusText),
            Text(
              'Players: ${game.players.map((p) => p.displayName).join(", ")}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: game.status != GameStatus.completed
            ? const Icon(Icons.arrow_forward_ios)
            : null,
      ),
    );
  }
}

/// Text formatter to convert input to uppercase
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
