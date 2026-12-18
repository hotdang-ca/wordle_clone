import 'dart:math';

import 'package:wordle_clone/models/word_list.dart';

enum WordlePositionResult {
  present,
  correct,
  absent,
}

/// At the start of the game, this will hold a word, and provide
/// methods for which to guess the word.
class WordleResult {
  static bool isWinner(List<WordlePositionResult> result) {
    return result.every((e) => e == WordlePositionResult.correct);
  }

  final String word;

  WordleResult({required this.word});

  factory WordleResult.fromWordList() {
    return WordleResult(
        word: wordList.elementAt(Random().nextInt(wordList.length - 1)));
  }

  List<WordlePositionResult> guessResult(String guess) {
    if (guess.length != 5) {
      throw ('Incorrect length.');
    }

    List<WordlePositionResult> wordleResult =
        List.filled(5, WordlePositionResult.absent);

    // Normalize to lowercase for comparison
    final targetWord = word.toLowerCase();
    final guessWord = guess.toLowerCase();

    // Track available letters in the target word to handle duplicates correctly
    Map<String, int> letterCounts = {};
    for (int i = 0; i < targetWord.length; i++) {
      String letter = targetWord[i];
      letterCounts[letter] = (letterCounts[letter] ?? 0) + 1;
    }

    // First pass: Check for exact matches (Green)
    for (int i = 0; i < 5; i++) {
      if (guessWord[i] == targetWord[i]) {
        wordleResult[i] = WordlePositionResult.correct;
        letterCounts[guessWord[i]] = letterCounts[guessWord[i]]! - 1;
      }
    }

    // Second pass: Check for presence (Yellow)
    for (int i = 0; i < 5; i++) {
      if (wordleResult[i] == WordlePositionResult.correct) {
        continue;
      }

      String letter = guessWord[i];
      if (letterCounts.containsKey(letter) && letterCounts[letter]! > 0) {
        wordleResult[i] = WordlePositionResult.present;
        letterCounts[letter] = letterCounts[letter]! - 1;
      } else {
        wordleResult[i] = WordlePositionResult.absent;
      }
    }

    return wordleResult;
  }

  // @override
  // String toString() {
  //   /// TODO: returns a string representing all guesses
  //   // const String absent = '⬜';
  //   // const String present = '🟨';
  //   // const String correct = '🟩';

  //   return super.toString();
  // }
}
