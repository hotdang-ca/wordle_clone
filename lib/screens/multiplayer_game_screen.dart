import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wordle_clone/logic/multiplayer_provider.dart';
import 'package:wordle_clone/models/game_session.dart';
import 'package:wordle_clone/models/word_list.dart';
import 'package:wordle_clone/models/wordle_result.dart';
import 'package:wordle_clone/widgets/multiplayer_guess_row.dart';
import 'package:wordle_clone/widgets/game_result_dialog.dart';
import 'package:wordle_clone/widgets/virtual_keyboard.dart';

/// Multiplayer game screen for turn-based Wordle
class MultiplayerGameScreen extends StatefulWidget {
  const MultiplayerGameScreen({Key? key}) : super(key: key);

  @override
  State<MultiplayerGameScreen> createState() => _MultiplayerGameScreenState();
}

class _MultiplayerGameScreenState extends State<MultiplayerGameScreen> {
  final FocusNode focusNode = FocusNode();
  String currentGuess = '';
  String? errorMessage;
  bool _isSubmitting = false;
  bool _isResultDialogShown = false;

  @override
  void initState() {
    super.initState();
    // Request focus for keyboard input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(focusNode);
    });

    // Listen for game state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final multiplayerProvider = context.read<MultiplayerProvider>();
      multiplayerProvider.addListener(_checkGameState);
    });
  }

  @override
  void dispose() {
    final multiplayerProvider = context.read<MultiplayerProvider>();
    multiplayerProvider.removeListener(_checkGameState);
    focusNode.dispose();
    super.dispose();
  }

  void _checkGameState() {
    if (!mounted) return;

    final provider = context.read<MultiplayerProvider>();
    final session = provider.currentGameSession;

    if (session != null &&
        session.status == 'active' &&
        session.players.length == 1 &&
        !_isResultDialogShown) {
      // Everyone else left
      _isResultDialogShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Game Over'),
          content: const Text(
              'Everyone else has left the game. You are the last one standing!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Return to lobby
                provider.leaveGame();
              },
              child: const Text('Return to Lobby'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _showDialogIfRequired(String? message) async {
    if (message == null) return;

    // Clear error state to prevent repeated triggers
    setState(() => errorMessage = null);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _handleKeyEvent(KeyEvent keyEvent) {
    if (keyEvent is KeyUpEvent) return;
    if (_isSubmitting) return;

    final multiplayerProvider = context.read<MultiplayerProvider>();
    if (!multiplayerProvider.isMyTurn) return;

    final logicalKey = keyEvent.logicalKey;

    // Enter key
    if (logicalKey == LogicalKeyboardKey.enter ||
        logicalKey == LogicalKeyboardKey.numpadEnter) {
      _submitGuess();
      return;
    }

    // Backspace
    if (logicalKey == LogicalKeyboardKey.backspace ||
        logicalKey == LogicalKeyboardKey.delete) {
      if (currentGuess.isNotEmpty) {
        setState(() {
          currentGuess = currentGuess.substring(0, currentGuess.length - 1);
        });
      }
      return;
    }

    // Letters
    if (keyEvent.character != null &&
        keyEvent.character!.isNotEmpty &&
        RegExp(r'[a-zA-Z]').hasMatch(keyEvent.character!)) {
      if (currentGuess.length < 5) {
        setState(() {
          currentGuess += keyEvent.character!.toLowerCase();
        });
      }
    }
  }

  Future<void> _submitGuess() async {
    if (currentGuess.length != 5) {
      setState(() => errorMessage = 'Not enough letters');
      return;
    }

    if (!wordList.contains(currentGuess) &&
        !uncommonWordList.contains(currentGuess)) {
      setState(() => errorMessage = 'Not in word list');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final multiplayerProvider = context.read<MultiplayerProvider>();
      final gameSession = multiplayerProvider.currentGameSession;

      if (gameSession == null) return;

      // Calculate results locally
      // Note: In a real secure app, this should be done on the server (Cloud Functions)
      // But for this implementation, we'll do it client-side as requested
      final wordleResult = WordleResult(word: gameSession.word);
      final results = wordleResult.guessResult(currentGuess);

      final success =
          await multiplayerProvider.submitGuess(currentGuess, results);

      if (success) {
        setState(() {
          currentGuess = '';
        });

        // Check if game over (winner or max guesses)
        if (WordleResult.isWinner(results)) {
          // Winner logic handled by provider/service, UI will update via stream
        }
      } else {
        setState(() => errorMessage = 'Failed to submit guess');
      }
    } catch (e) {
      setState(() => errorMessage = 'Error: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _handleVirtualKeyTap(String letter) {
    if (_isSubmitting) return;

    final multiplayerProvider = context.read<MultiplayerProvider>();
    if (!multiplayerProvider.isMyTurn) return;

    if (currentGuess.length < 5) {
      setState(() {
        currentGuess += letter;
      });
    }
  }

  void _handleVirtualBackspace() {
    if (_isSubmitting) return;

    final multiplayerProvider = context.read<MultiplayerProvider>();
    if (!multiplayerProvider.isMyTurn) return;

    if (currentGuess.isNotEmpty) {
      setState(() {
        currentGuess = currentGuess.substring(0, currentGuess.length - 1);
      });
    }
  }

  Map<String, WordlePositionResult> _getLetterStates(GameSession gameSession) {
    final Map<String, WordlePositionResult> states = {};

    for (final guess in gameSession.guesses) {
      for (int i = 0; i < guess.word.length; i++) {
        final letter = guess.word[i];
        final result = guess.results[i];

        // Only update if we don't have a better result already
        if (!states.containsKey(letter) ||
            result.index > (states[letter]?.index ?? -1)) {
          states[letter] = result;
        }
      }
    }

    return states;
  }

  @override
  Widget build(BuildContext context) {
    final multiplayerProvider = context.watch<MultiplayerProvider>();
    final gameSession = multiplayerProvider.currentGameSession;

    if (gameSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Multiplayer Game')),
        body: const Center(child: Text('No active game')),
      );
    }

    final isMyTurn = multiplayerProvider.isMyTurn;
    final currentPlayer = multiplayerProvider.currentPlayer;

    // Show dialog if needed
    if (errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDialogIfRequired(errorMessage);
      });
    }

    // Check for game completion
    if (gameSession.status == GameStatus.completed && !_isResultDialogShown) {
      _isResultDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => GameResultDialog(
            isWinner: currentPlayer?.isWinner ?? false,
            word: gameSession.word,
            attempts: currentPlayer?.guessCount ?? 0,
            onReturnToLobby: () {
              Navigator.of(context).pop(); // Close dialog
              context.read<MultiplayerProvider>().leaveGame();
              Navigator.of(context).pop(); // Return to lobby
            },
          ),
        );
      });
    }

    // Waiting Room UI
    if (gameSession.status == GameStatus.waiting) {
      final isHost = gameSession.players.isNotEmpty &&
          gameSession.players.first.userId == currentPlayer?.userId;

      return Scaffold(
        appBar: AppBar(
          title: Text(gameSession.joinCode != null
              ? 'Code: ${gameSession.joinCode}'
              : 'Waiting Room'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () {
                if (gameSession.joinCode != null) {
                  // Construct full URL
                  final String deepLink = Uri.base.replace(
                    queryParameters: {'code': gameSession.joinCode},
                  ).toString();

                  Clipboard.setData(ClipboardData(text: deepLink));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Game link copied to clipboard!')),
                  );
                }
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Players Joined:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: gameSession.players.length,
                  itemBuilder: (context, index) {
                    final player = gameSession.players[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(player.displayName.substring(0, 1)),
                      ),
                      title: Text(player.displayName),
                      subtitle: index == 0 ? const Text('Host') : null,
                    );
                  },
                ),
              ),
              if (isHost)
                ElevatedButton(
                  onPressed: gameSession.players.length >= 2
                      ? () async {
                          await context.read<MultiplayerProvider>().startGame();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.green,
                  ),
                  child: Text(
                    gameSession.players.length < 2
                        ? 'Waiting for more players...'
                        : 'Start Game',
                    style: const TextStyle(fontSize: 18),
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Waiting for host to start game...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(gameSession.joinCode != null
            ? 'Code: ${gameSession.joinCode}'
            : 'Multiplayer Game'),
        centerTitle: true,
      ),
      body: KeyboardListener(
        focusNode: focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          children: [
            Column(
              children: [
                // Game status bar
                Container(
                  height: 100,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.grey.withOpacity(0.1),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: gameSession.players.length,
                    itemBuilder: (context, index) {
                      final player = gameSession.players[index];
                      final isCurrentTurn =
                          player.userId == gameSession.currentTurnUserId;
                      final isYou = player.userId == currentPlayer?.userId;

                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: _PlayerInfo(
                          name: player.displayName,
                          guessCount: player.guessCount,
                          isCurrentTurn: isCurrentTurn,
                          isYou: isYou,
                          isWinner: player.isWinner,
                          hasCompleted: player.hasCompleted,
                        ),
                      );
                    },
                  ),
                ),

                // Turn indicator
                Container(
                  padding: const EdgeInsets.all(8),
                  color: isMyTurn ? Colors.green : Colors.orange,
                  child: Text(
                    isMyTurn
                        ? 'Your Turn!'
                        : '${gameSession.getPlayer(gameSession.currentTurnUserId)?.displayName ?? "Someone"}\'s Turn',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // Game board
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // Render the shared board (max 6 rows)
                          ...List.generate(6, (index) {
                            String guess = '';
                            List<WordlePositionResult>? results;
                            bool isCurrentGuessRow = false;
                            String? playerName;

                            if (index < gameSession.guesses.length) {
                              // Existing guess from shared list
                              final multiplayerGuess =
                                  gameSession.guesses[index];
                              guess = multiplayerGuess.word;
                              results = multiplayerGuess.results;
                              playerName = multiplayerGuess.playerName;
                            } else if (index == gameSession.guesses.length &&
                                isMyTurn) {
                              // Current player's active guess row
                              guess = currentGuess;
                              isCurrentGuessRow = true;
                            }

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                children: [
                                  MultiplayerGuessRow(
                                    guess: guess,
                                    results: results,
                                    isCurrentGuess: isCurrentGuessRow,
                                  ),
                                  if (playerName != null &&
                                      playerName.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        playerName,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                          if (gameSession.guesses.length < 6 && isMyTurn)
                            const Padding(
                              padding: EdgeInsets.only(top: 16.0),
                              child: Text(
                                'Type your guess...',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Virtual Keyboard
                if (gameSession.guesses.length < 6)
                  VirtualKeyboard(
                    onKeyTap: _handleVirtualKeyTap,
                    onEnter: _submitGuess,
                    onBackspace: _handleVirtualBackspace,
                    letterStates: _getLetterStates(gameSession),
                  ),

                const SizedBox(height: 16),

                // Leave Game Button
                ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Leave Game?'),
                        content: const Text(
                          'Are you sure you want to leave this game? You won\'t be able to rejoin.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.of(context).pop(); // Close dialog
                              final provider =
                                  context.read<MultiplayerProvider>();
                              await provider.leaveGame();
                              if (mounted) {
                                Navigator.of(context).pop(); // Return to lobby
                              }
                            },
                            style: TextButton.styleFrom(
                                foregroundColor: Colors.red),
                            child: const Text('Leave Game'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Leave Game'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            if (multiplayerProvider.isLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Widget to display player information
class _PlayerInfo extends StatelessWidget {
  final String name;
  final int guessCount;
  final bool isCurrentTurn;
  final bool isYou;
  final bool isWinner;
  final bool hasCompleted;

  const _PlayerInfo({
    required this.name,
    required this.guessCount,
    required this.isCurrentTurn,
    required this.isYou,
    this.isWinner = false,
    this.hasCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isCurrentTurn
            ? Colors.green.withOpacity(0.2)
            : (isDark ? Colors.grey[850] : Colors.white),
        borderRadius: BorderRadius.circular(8),
        border: isCurrentTurn
            ? Border.all(color: Colors.green, width: 2)
            : (isDark ? Border.all(color: Colors.grey[700]!, width: 1) : null),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                isYou ? 'You' : 'Player',
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              if (isWinner)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child:
                      Icon(Icons.emoji_events, size: 12, color: Colors.amber),
                ),
            ],
          ),
          Text(
            name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isCurrentTurn ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            'Guesses: $guessCount',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[300] : Colors.black87,
            ),
          ),
          if (hasCompleted && !isWinner)
            const Text('❌', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
