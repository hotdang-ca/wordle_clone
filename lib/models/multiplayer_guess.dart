import 'package:wordle_clone/models/wordle_result.dart';

/// Represents a single guess in a multiplayer game
class MultiplayerGuess {
  final String userId;
  final String word;
  final List<WordlePositionResult> results;
  final String playerName;
  final DateTime timestamp;

  MultiplayerGuess({
    required this.userId,
    required this.word,
    required this.results,
    this.playerName = '',
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Create from Map (Firestore)
  factory MultiplayerGuess.fromMap(Map<String, dynamic> map) {
    return MultiplayerGuess(
      userId: map['userId'] as String,
      word: map['word'] as String,
      results: (map['results'] as String)
          .split('')
          .map((e) => WordlePositionResult.values[int.parse(e)])
          .toList(),
      playerName: map['playerName'] as String? ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int)
          : null,
    );
  }

  /// Convert to Map (Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'word': word,
      'results': results.map((r) => r.index).join(''),
      'playerName': playerName,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
