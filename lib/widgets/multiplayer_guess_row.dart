import 'package:flutter/material.dart';
import 'package:wordle_clone/models/wordle_result.dart';
import 'package:wordle_clone/widgets/wordle_guess_box.dart';

/// A row of guess boxes for multiplayer mode
/// Displays a guess string and optional results
class MultiplayerGuessRow extends StatelessWidget {
  final String guess;
  final List<WordlePositionResult>? results;
  final bool isCurrentGuess;

  const MultiplayerGuessRow({
    Key? key,
    required this.guess,
    this.results,
    this.isCurrentGuess = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (idx) {
          String letter = '';
          if (idx < guess.length) {
            letter = guess[idx];
          }

          WordlePositionResult? result;
          if (results != null && idx < results!.length) {
            result = results![idx];
          }

          return WordleGuessBox(
            guess: letter,
            result: result,
          );
        },
      ),
    );
  }
}
