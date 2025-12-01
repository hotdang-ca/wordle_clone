import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wordle_clone/models/player.dart';
import 'package:wordle_clone/models/multiplayer_guess.dart';

/// Game status enum
enum GameStatus {
  waiting, // Waiting for players to join
  active, // Game in progress
  completed, // Game finished
}

/// Represents a multiplayer game session
class GameSession {
  final String id;
  final String word;
  final GameStatus status;
  final List<Player> players;
  final List<String> playerIds; // For easier querying
  final String currentTurnUserId;
  final List<MultiplayerGuess> guesses; // Shared list of guesses
  final DateTime createdAt;
  final String? joinCode;
  final bool isPrivate;

  GameSession({
    required this.id,
    required this.word,
    required this.status,
    required this.players,
    required this.currentTurnUserId,
    List<String>? playerIds,
    List<MultiplayerGuess>? guesses,
    DateTime? createdAt,
    this.joinCode,
    this.isPrivate = false,
  })  : playerIds = playerIds ?? players.map((p) => p.userId).toList(),
        guesses = guesses ?? [],
        createdAt = createdAt ?? DateTime.now();

  /// Create GameSession from Firestore document
  factory GameSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final players = (data['players'] as List<dynamic>?)
            ?.map((p) => Player.fromMap(p as Map<String, dynamic>))
            .toList() ??
        [];

    return GameSession(
      id: doc.id,
      word: data['word'] as String,
      status: GameStatus.values.firstWhere(
        (e) => e.toString() == 'GameStatus.${data['status']}',
        orElse: () => GameStatus.waiting,
      ),
      players: players,
      playerIds: (data['playerIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          players.map((p) => p.userId).toList(),
      currentTurnUserId: data['currentTurnUserId'] as String? ?? '',
      guesses: (data['guesses'] as List<dynamic>?)
              ?.map((g) => MultiplayerGuess.fromMap(g as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      joinCode: data['joinCode'] as String?,
      isPrivate: data['isPrivate'] as bool? ?? false,
    );
  }

  /// Convert GameSession to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'status': status.toString().split('.').last,
      'players': players.map((p) => p.toMap()).toList(),
      'playerIds': playerIds,
      'currentTurnUserId': currentTurnUserId,
      'guesses': guesses.map((g) => g.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'joinCode': joinCode,
      'isPrivate': isPrivate,
    };
  }

  /// Create a copy with updated fields
  GameSession copyWith({
    String? id,
    String? word,
    GameStatus? status,
    List<Player>? players,
    List<String>? playerIds,
    String? currentTurnUserId,
    List<MultiplayerGuess>? guesses,
    DateTime? createdAt,
    String? joinCode,
    bool? isPrivate,
  }) {
    return GameSession(
      id: id ?? this.id,
      word: word ?? this.word,
      status: status ?? this.status,
      players: players ?? this.players,
      playerIds: playerIds ?? this.playerIds,
      currentTurnUserId: currentTurnUserId ?? this.currentTurnUserId,
      guesses: guesses ?? this.guesses,
      createdAt: createdAt ?? this.createdAt,
      joinCode: joinCode ?? this.joinCode,
      isPrivate: isPrivate ?? this.isPrivate,
    );
  }

  /// Check if it's a specific user's turn
  bool isUserTurn(String userId) {
    return currentTurnUserId == userId && status == GameStatus.active;
  }

  /// Get player by user ID
  Player? getPlayer(String userId) {
    try {
      return players.firstWhere((p) => p.userId == userId);
    } catch (e) {
      return null;
    }
  }

  /// Get next player's turn
  String getNextTurnUserId() {
    if (players.isEmpty) return '';

    final currentIndex =
        players.indexWhere((p) => p.userId == currentTurnUserId);
    if (currentIndex == -1) return players.first.userId;

    final nextIndex = (currentIndex + 1) % players.length;
    return players[nextIndex].userId;
  }

  @override
  String toString() {
    return 'GameSession(id: $id, status: $status, players: ${players.length}, currentTurn: $currentTurnUserId)';
  }
}
