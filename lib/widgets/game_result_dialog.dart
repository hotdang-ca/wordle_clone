import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GameResultDialog extends StatelessWidget {
  final bool isWinner;
  final String word;
  final int attempts;
  final VoidCallback onReturnToLobby;

  const GameResultDialog({
    Key? key,
    required this.isWinner,
    required this.word,
    required this.attempts,
    required this.onReturnToLobby,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        isWinner ? 'Victory!' : 'Game Over',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isWinner ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isWinner ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
            size: 64,
            color: isWinner ? Colors.amber : Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            isWinner
                ? 'You guessed the word in $attempts attempts!'
                : 'Better luck next time!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          const Text(
            'The word was:',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            word,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Enjoyed this game?',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final Uri url = Uri.parse('https://www.fourandahalfgiraffes.ca/');
              if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                // Handle error silently
              }
            },
            child: Column(
              children: [
                Image.asset(
                  'assets/images/four_and_half_giraffes_logo.png',
                  height: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Another small project built with ❤️ by',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'James Perih @ Four and A Half Giraffes, Ltd.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Building Small, Useful Things for Your Business',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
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
        ],
      ),
      actions: [
        TextButton(
          onPressed: onReturnToLobby,
          child: const Text('Return to Lobby'),
        ),
      ],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
