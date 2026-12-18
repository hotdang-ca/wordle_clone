import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:wordle_clone/firebase_options.dart';
import 'package:wordle_clone/logic/guess_provider.dart';
import 'package:wordle_clone/logic/multiplayer_provider.dart';
import 'package:wordle_clone/logic/theme_provider.dart';
import 'package:wordle_clone/screens/game_mode_screen.dart';
import 'package:wordle_clone/services/firebase_service.dart';
import 'package:wordle_clone/widgets/win_screen.dart';
import 'package:wordle_clone/widgets/wordle_guess_row.dart';
import 'package:wordle_clone/widgets/virtual_keyboard.dart';
import 'package:wordle_clone/models/wordle_result.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Sign in anonymously
  final firebaseService = FirebaseService();
  await firebaseService.signInAnonymously();

  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => GuessProvider()),
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    Provider<FirebaseService>.value(value: firebaseService),
    ChangeNotifierProvider(create: (_) => MultiplayerProvider(firebaseService)),
  ], child: const WordleApp()));
}

class WordleApp extends StatelessWidget {
  const WordleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Wordle Clone',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const GameModeScreen(),
    );
  }
}

class WordleHome extends StatelessWidget {
  final String title;
  final FocusNode focusNode = FocusNode();
  WordleHome({required this.title, Key? key}) : super(key: key);

  Future<void> _showDialogIfRequired(
      BuildContext context, String? errorMessage) async {
    if (errorMessage == null) {
      return;
    }

    context.read<GuessProvider>().clearErrors();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('AlertDialog Title'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(errorMessage),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Darn'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isWinner = context.watch<GuessProvider>().isWinner;
    String? errorMessage = context.watch<GuessProvider>().errorMessage;

    Future.delayed(const Duration(milliseconds: 500), () async {
      await _showDialogIfRequired(context, errorMessage);
    });

    FocusScope.of(context).requestFocus(focusNode);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: isWinner
          ? const WinScreen()
          : KeyboardListener(
              focusNode: focusNode,
              autofocus: true,
              onKeyEvent: context.read<GuessProvider>().handleKeyEvent,
              child: Column(
                children: [
                  // Scrollable Game Board
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          const SizedBox(height: 20),
                          const WordleGuessRow(guessAttempt: 0),
                          const WordleGuessRow(guessAttempt: 1),
                          const WordleGuessRow(guessAttempt: 2),
                          const WordleGuessRow(guessAttempt: 3),
                          const WordleGuessRow(guessAttempt: 4),
                          const WordleGuessRow(guessAttempt: 5),
                          if (kDebugMode)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                    'Guess: ${context.read<GuessProvider>().currentGuess + 1}/${GuessProvider.maxGuesses}\n${context.read<GuessProvider>().currentWordGuess}'),
                                Text(context.read<GuessProvider>().currentWord),
                                Text(
                                    'Letter Index: ${context.read<GuessProvider>().currentGuessIndex + 1}/5'),
                              ],
                            ),
                          const SizedBox(height: 16),
                          // End Game Button
                          ElevatedButton.icon(
                            onPressed: () {
                              final provider = context.read<GuessProvider>();
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('End Game'),
                                  content: Text(
                                    'The word was: ${provider.currentWord}\n\nYou made ${provider.currentGuess} guesses.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                        Navigator.of(context)
                                            .pop(); // Return to menu
                                      },
                                      child: const Text('Return to Menu'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.exit_to_app),
                            label: const Text('End Game'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // Fixed Bottom Section (Keyboard & Branding)
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),
                        VirtualKeyboard(
                          onKeyTap: (letter) {
                            context.read<GuessProvider>().addLetter(letter);
                          },
                          onEnter: () {
                            context.read<GuessProvider>().submitGuess();
                          },
                          onBackspace: () {
                            context.read<GuessProvider>().removeLetter();
                          },
                          letterStates: _getLetterStates(context),
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final Uri url = Uri.parse(
                                'https://www.fourandahalfgiraffes.ca/');
                            if (!await launchUrl(url,
                                mode: LaunchMode.externalApplication)) {
                              // Handle error silently
                            }
                          },
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/images/four_and_half_giraffes_logo.png',
                                height: 24,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Built with ❤️ by Four and A Half Giraffes',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'www.fourandahalfgiraffes.ca',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.blue[700],
                                  decoration: TextDecoration.underline,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8), // Bottom padding
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Map<String, WordlePositionResult> _getLetterStates(BuildContext context) {
    final provider = context.read<GuessProvider>();
    final Map<String, WordlePositionResult> states = {};

    for (int guessIndex = 0; guessIndex < provider.currentGuess; guessIndex++) {
      final guess = provider.guesses[guessIndex];
      final results = provider.guessResults[guessIndex];

      for (int i = 0; i < guess.length; i++) {
        final letter = guess[i];
        final result = results[i];

        // Only update if we don't have a better result already
        if (!states.containsKey(letter) ||
            result.index > (states[letter]?.index ?? -1)) {
          states[letter] = result;
        }
      }
    }

    return states;
  }
}
