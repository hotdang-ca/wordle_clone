import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a player in a multiplayer game
class Player {
  final String userId;
  final String displayName;
  final int guessCount;
  final bool hasCompleted;
  final bool isWinner;
  final DateTime joinedAt;

  Player({
    required this.userId,
    required this.displayName,
    this.guessCount = 0,
    this.hasCompleted = false,
    this.isWinner = false,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  /// Create Player from Firestore document
  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      userId: map['userId'] as String,
      displayName: map['displayName'] as String,
      guessCount: map['guessCount'] as int? ?? 0,
      hasCompleted: map['hasCompleted'] as bool? ?? false,
      isWinner: map['isWinner'] as bool? ?? false,
      joinedAt: (map['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert Player to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'displayName': displayName,
      'guessCount': guessCount,
      'hasCompleted': hasCompleted,
      'isWinner': isWinner,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }

  /// Create a copy with updated fields
  Player copyWith({
    String? userId,
    String? displayName,
    int? guessCount,
    bool? hasCompleted,
    bool? isWinner,
    DateTime? joinedAt,
  }) {
    return Player(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      guessCount: guessCount ?? this.guessCount,
      hasCompleted: hasCompleted ?? this.hasCompleted,
      isWinner: isWinner ?? this.isWinner,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  String toString() {
    return 'Player(userId: $userId, displayName: $displayName, guessCount: $guessCount, hasCompleted: $hasCompleted, isWinner: $isWinner)';
  }
}
