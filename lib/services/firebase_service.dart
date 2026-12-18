import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wordle_clone/models/game_session.dart';
import 'package:wordle_clone/models/player.dart';
import 'package:wordle_clone/models/word_list.dart';
import 'package:wordle_clone/models/wordle_result.dart';
import 'package:wordle_clone/models/multiplayer_guess.dart';
import 'package:wordle_clone/services/name_generator_service.dart';

/// Service for Firebase operations
class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _gameSessionsCollection =>
      _firestore.collection('gameSessions');

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Sign in anonymously
  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      final user = userCredential.user;

      if (user != null) {
        // Create user profile if it doesn't exist
        await _createUserProfileIfNeeded(user.uid);
      }

      return user;
    } catch (e) {
      print('Error signing in anonymously: $e');
      return null;
    }
  }

  /// Create user profile in Firestore
  Future<void> _createUserProfileIfNeeded(String userId) async {
    final userDoc = await _usersCollection.doc(userId).get();

    if (!userDoc.exists) {
      await _usersCollection.doc(userId).set({
        'displayName': NameGeneratorService.generate(),
        'createdAt': FieldValue.serverTimestamp(),
        'stats': {
          'gamesPlayed': 0,
          'gamesWon': 0,
        },
      });
    }
  }

  /// Update user display name
  Future<void> updateDisplayName(String displayName) async {
    final userId = currentUser?.uid;
    if (userId == null) return;

    await _usersCollection.doc(userId).update({
      'displayName': displayName,
    });
  }

  /// Get user display name
  Future<String> getDisplayName(String userId) async {
    try {
      final userDoc = await _usersCollection.doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        return data['displayName'] as String? ?? 'Player';
      }
    } catch (e) {
      print('Error getting display name: $e');
    }
    return 'Player';
  }

  /// Generate a unique 6-character join code
  String _generateJoinCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // Excluding similar chars
    final random = Random();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Create a new game session
  Future<GameSession?> createGame({bool isPrivate = false}) async {
    final userId = currentUser?.uid;
    if (userId == null) return null;

    try {
      final displayName = await getDisplayName(userId);
      final word = wordList[Random().nextInt(wordList.length)].toUpperCase();
      final joinCode = isPrivate ? _generateJoinCode() : null;

      final player = Player(
        userId: userId,
        displayName: displayName,
      );

      final gameData = {
        'word': word,
        'status': 'waiting',
        'players': [player.toMap()],
        'playerIds': [userId], // Initialize playerIds
        'currentTurnUserId': userId,
        'guesses': [], // Initialize as empty list for shared board
        // 'results': {}, // Removed as results are now part of MultiplayerGuess objects
        'createdAt': FieldValue.serverTimestamp(),
        'joinCode': joinCode,
        'isPrivate': isPrivate,
      };

      final docRef = await _gameSessionsCollection.add(gameData);
      final doc = await docRef.get();

      return GameSession.fromFirestore(doc);
    } catch (e) {
      print('Error creating game: $e');
      return null;
    }
  }

  /// Join a game by code
  Future<GameSession?> joinGameByCode(String joinCode) async {
    final userId = currentUser?.uid;
    if (userId == null) return null;

    try {
      final displayName = await getDisplayName(userId);

      // Find game with matching join code
      final querySnapshot = await _gameSessionsCollection
          .where('joinCode', isEqualTo: joinCode.toUpperCase())
          .where('status', isEqualTo: 'waiting')
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null; // No game found
      }

      final gameDoc = querySnapshot.docs.first;
      final gameSession = GameSession.fromFirestore(gameDoc);

      // Check if user already in game
      if (gameSession.players.any((p) => p.userId == userId)) {
        return gameSession;
      }

      // Add player to game
      final newPlayer = Player(
        userId: userId,
        displayName: displayName,
      );

      await gameDoc.reference.update({
        'players': FieldValue.arrayUnion([newPlayer.toMap()]),
        'playerIds': FieldValue.arrayUnion([userId]), // Add to playerIds
        // 'status': 'active', // Don't auto-start, wait for host
      });

      final updatedDoc = await gameDoc.reference.get();
      return GameSession.fromFirestore(updatedDoc);
    } catch (e) {
      print('Error joining game: $e');
      return null;
    }
  }

  /// Start the game (host only)
  Future<bool> startGame(String gameId) async {
    try {
      await _gameSessionsCollection.doc(gameId).update({
        'status': 'active',
      });
      return true;
    } catch (e) {
      print('Error starting game: $e');
      return false;
    }
  }

  /// Join a specific game by ID
  Future<GameSession?> joinGame(String gameId) async {
    final userId = currentUser?.uid;
    if (userId == null) return null;

    try {
      final displayName = await getDisplayName(userId);
      final gameDoc = await _gameSessionsCollection.doc(gameId).get();

      if (!gameDoc.exists) return null;

      final gameSession = GameSession.fromFirestore(gameDoc);

      // Check if user already in game
      if (gameSession.players.any((p) => p.userId == userId)) {
        return gameSession;
      }

      // Add player to game
      final newPlayer = Player(
        userId: userId,
        displayName: displayName,
      );

      await gameDoc.reference.update({
        'players': FieldValue.arrayUnion([newPlayer.toMap()]),
        'playerIds': FieldValue.arrayUnion([userId]), // Add to playerIds
        // 'status': 'active', // Don't auto-start
      });

      final updatedDoc = await gameDoc.reference.get();
      return GameSession.fromFirestore(updatedDoc);
    } catch (e) {
      print('Error joining game: $e');
      return null;
    }
  }

  /// Submit a guess for the current turn
  Future<bool> submitGuess(
    String gameId,
    String guess,
    List<WordlePositionResult> results,
  ) async {
    final userId = currentUser?.uid;
    if (userId == null) return false;

    try {
      final gameDoc = await _gameSessionsCollection.doc(gameId).get();
      if (!gameDoc.exists) return false;

      final gameSession = GameSession.fromFirestore(gameDoc);

      // Verify it's the user's turn
      if (!gameSession.isUserTurn(userId)) {
        return false;
      }

      // Create new guess object
      final newGuess = MultiplayerGuess(
        userId: userId,
        word: guess,
        results: results,
        playerName: await getDisplayName(userId),
      );

      // Append to shared list
      final currentGuesses = gameSession.guesses;
      currentGuesses.add(newGuess);

      // Check for winner (any correct guess wins for everyone)
      final isWinner = results.every((r) => r == WordlePositionResult.correct);

      // Check for game over (win or max 6 guesses total)
      final isGameOver = isWinner || currentGuesses.length >= 6;

      // Update player status
      final updatedPlayers = gameSession.players.map((p) {
        // In cooperative mode, everyone wins if one wins
        // Everyone completes if game over
        return p.copyWith(
          isWinner: isWinner ? true : (isGameOver ? false : p.isWinner),
          hasCompleted: isGameOver ? true : p.hasCompleted,
          guessCount:
              currentGuesses.length, // Shared guess count? Or individual?
          // Let's track individual contribution maybe?
          // But for now, let's just say guessCount is total guesses.
        );
      }).toList();

      // Determine next turn
      String nextTurnUserId = gameSession.currentTurnUserId;
      if (!isGameOver) {
        nextTurnUserId = gameSession.getNextTurnUserId();
      }

      await gameDoc.reference.update({
        'guesses': currentGuesses.map((g) => g.toMap()).toList(),
        'players': updatedPlayers.map((p) => p.toMap()).toList(),
        'currentTurnUserId': nextTurnUserId,
        'status': isGameOver ? 'completed' : 'active',
      });

      // Update stats if winner
      if (isWinner) {
        // Credit everyone for the win? Or just the guesser?
        // Cooperative = everyone wins.
        for (final p in gameSession.players) {
          await _usersCollection.doc(p.userId).update({
            'stats.gamesPlayed': FieldValue.increment(1),
            'stats.gamesWon': FieldValue.increment(1),
          });
        }
      } else if (isGameOver) {
        for (final p in gameSession.players) {
          await _usersCollection.doc(p.userId).update({
            'stats.gamesPlayed': FieldValue.increment(1),
          });
        }
      }

      return true;
    } catch (e) {
      print('Error submitting guess: $e');
      return false;
    }
  }

  /// Mark player as winner
  Future<void> markWinner(String gameId, String userId) async {
    try {
      final gameDoc = await _gameSessionsCollection.doc(gameId).get();
      if (!gameDoc.exists) return;

      final gameSession = GameSession.fromFirestore(gameDoc);

      final updatedPlayers = gameSession.players.map((p) {
        if (p.userId == userId) {
          return p.copyWith(hasCompleted: true, isWinner: true);
        }
        return p;
      }).toList();

      await gameDoc.reference.update({
        'players': updatedPlayers.map((p) => p.toMap()).toList(),
        'status': 'completed',
      });

      // Update user stats
      await _usersCollection.doc(userId).update({
        'stats.gamesPlayed': FieldValue.increment(1),
        'stats.gamesWon': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error marking winner: $e');
    }
  }

  /// Complete game (no winner)
  Future<void> completeGame(String gameId) async {
    try {
      await _gameSessionsCollection.doc(gameId).update({
        'status': 'completed',
      });
    } catch (e) {
      print('Error completing game: $e');
    }
  }

  /// Get active games for current user
  Stream<List<GameSession>> getActiveGames() {
    final userId = currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _gameSessionsCollection
        .where('playerIds',
            arrayContains: userId) // Use playerIds for robust querying
        .where('status', whereIn: ['waiting', 'active'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => GameSession.fromFirestore(doc))
              .toList();
        });
  }

  /// Listen to game updates
  Stream<GameSession?> listenToGame(String gameId) {
    return _gameSessionsCollection.doc(gameId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return GameSession.fromFirestore(doc);
    });
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Leave a game
  Future<void> leaveGame(String gameId) async {
    final userId = currentUser?.uid;
    if (userId == null) return;

    try {
      final gameDoc = await _gameSessionsCollection.doc(gameId).get();
      if (!gameDoc.exists) return;

      final gameSession = GameSession.fromFirestore(gameDoc);

      // Remove player
      final updatedPlayers = gameSession.players
          .where((p) => p.userId != userId)
          .map((p) => p.toMap())
          .toList();

      final updatedPlayerIds =
          gameSession.playerIds.where((id) => id != userId).toList();

      if (updatedPlayers.isEmpty) {
        // Last player left, delete the game
        await _gameSessionsCollection.doc(gameId).delete();
        return;
      }

      final updates = <String, dynamic>{
        'players': updatedPlayers,
        'playerIds': updatedPlayerIds,
      };

      // If it was this player's turn, advance to next player
      if (gameSession.currentTurnUserId == userId) {
        // Pass turn to the first remaining player
        updates['currentTurnUserId'] = updatedPlayers.first['userId'];
      }

      await _gameSessionsCollection.doc(gameId).update(updates);
    } catch (e) {
      print('Error leaving game: $e');
      rethrow;
    }
  }
}
