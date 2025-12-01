import 'package:flutter/material.dart';
import 'package:wordle_clone/models/game_session.dart';
import 'package:wordle_clone/models/player.dart';
import 'package:wordle_clone/models/wordle_result.dart';
import 'package:wordle_clone/services/firebase_service.dart';

/// Provider for managing multiplayer game state
class MultiplayerProvider with ChangeNotifier {
  final FirebaseService _firebaseService;

  GameSession? _currentGameSession;
  List<GameSession> _activeGames = [];
  bool _isLoading = false;
  String? _error;

  MultiplayerProvider(this._firebaseService) {
    _listenToActiveGames();
  }

  // Getters
  GameSession? get currentGameSession => _currentGameSession;
  List<GameSession> get activeGames => _activeGames;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInMultiplayerGame => _currentGameSession != null;

  /// Listen to active games for current user
  void _listenToActiveGames() {
    _firebaseService.getActiveGames().listen((games) {
      _activeGames = games;
      notifyListeners();
    });
  }

  /// Create a new game
  Future<bool> createGame({bool isPrivate = false}) async {
    _setLoading(true);
    _clearError();

    try {
      final gameSession =
          await _firebaseService.createGame(isPrivate: isPrivate);

      if (gameSession != null) {
        _currentGameSession = gameSession;
        _listenToCurrentGame(gameSession.id);
        _setLoading(false);
        return true;
      } else {
        _setError('Failed to create game');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error creating game: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Join a game by code
  Future<bool> joinGameByCode(String joinCode) async {
    _setLoading(true);
    _clearError();

    try {
      final gameSession = await _firebaseService.joinGameByCode(joinCode);

      if (gameSession != null) {
        _currentGameSession = gameSession;
        _listenToCurrentGame(gameSession.id);
        _setLoading(false);
        return true;
      } else {
        _setError('Game not found or already started');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error joining game: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Join a specific game by ID
  Future<bool> joinGame(String gameId) async {
    _setLoading(true);
    _clearError();

    try {
      final gameSession = await _firebaseService.joinGame(gameId);

      if (gameSession != null) {
        _currentGameSession = gameSession;
        _listenToCurrentGame(gameSession.id);
        _setLoading(false);
        return true;
      } else {
        _setError('Game not found');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Error joining game: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Listen to current game updates
  void _listenToCurrentGame(String gameId) {
    _firebaseService.listenToGame(gameId).listen((gameSession) {
      if (gameSession != null) {
        _currentGameSession = gameSession;
        notifyListeners();
      }
    });
  }

  /// Leave current game
  Future<void> leaveGame() async {
    if (_currentGameSession == null) return;

    _setLoading(true);
    try {
      await _firebaseService.leaveGame(_currentGameSession!.id);
      _currentGameSession = null;
    } catch (e) {
      _setError('Error leaving game: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Check if it's current user's turn
  bool get isMyTurn {
    if (_currentGameSession == null) return false;
    final userId = _firebaseService.currentUser?.uid;
    if (userId == null) return false;
    return _currentGameSession!.isUserTurn(userId);
  }

  /// Get current user's player info
  Player? get currentPlayer {
    if (_currentGameSession == null) return null;
    final userId = _firebaseService.currentUser?.uid;
    if (userId == null) return null;
    return _currentGameSession!.getPlayer(userId);
  }

  /// Get opponent player info
  Player? get opponentPlayer {
    if (_currentGameSession == null) return null;
    final userId = _firebaseService.currentUser?.uid;
    if (userId == null) return null;

    return _currentGameSession!.players.firstWhere(
      (p) => p.userId != userId,
      orElse: () => Player(userId: '', displayName: 'Waiting...'),
    );
  }

  /// Submit a guess
  Future<bool> submitGuess(
      String guess, List<WordlePositionResult> results) async {
    if (_currentGameSession == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final success = await _firebaseService.submitGuess(
        _currentGameSession!.id,
        guess,
        results,
      );

      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Error submitting guess: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Start the game (host only)
  Future<bool> startGame() async {
    if (_currentGameSession == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final success = await _firebaseService.startGame(_currentGameSession!.id);
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Error starting game: $e');
      _setLoading(false);
      return false;
    }
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // User Profile Methods
  Future<String> getCurrentUserName() async {
    final userId = _firebaseService.currentUser?.uid;
    if (userId == null) return 'Guest';
    return await _firebaseService.getDisplayName(userId);
  }

  Future<void> updateUserName(String name) async {
    await _firebaseService.updateDisplayName(name);
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
