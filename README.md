# Wordle Clone - Multiplayer Turn-Based Edition

A Flutter-based multiplayer Wordle clone featuring turn-based gameplay, real-time synchronization, and support for up to 6 players. Built with Firebase for backend services and state management.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

## 🎮 Features

### Core Gameplay
- **Single Player Mode**: Classic Wordle experience with daily words
- **Multiplayer Mode**: Turn-based cooperative gameplay with shared board
- **6-Player Support**: Host-initiated games with waiting room
- **Real-time Sync**: Live updates using Firebase Firestore

### Multiplayer Features
- **Shared Board**: All players contribute to a single 6-guess board
- **Cooperative Win/Loss**: Team wins if anyone guesses correctly
- **Turn-Based System**: Players take turns making guesses
- **Wacky Names**: Fun auto-generated player names (e.g., "Zany Giraffe")
- **Multiple Games**: Join and manage multiple concurrent game sessions
- **Join Codes**: Easy game sharing with 6-character codes

### UI/UX
- **Dark Mode**: System preference detection with manual toggle
- **Material 3 Design**: Modern, polished interface
- **Waiting Room**: Pre-game lobby showing joined players
- **Loading Indicators**: Visual feedback for async operations
- **Error Handling**: Non-intrusive SnackBar notifications

## 🏗️ Architecture

### Tech Stack
- **Framework**: Flutter 3.0+
- **Language**: Dart
- **Backend**: Firebase (Firestore, Auth)
- **State Management**: Provider pattern
- **Routing**: MaterialApp with Navigator

### Project Structure

```
lib/
├── logic/                    # State management
│   ├── guess_provider.dart   # Single-player game state
│   ├── multiplayer_provider.dart  # Multiplayer game state
│   └── theme_provider.dart   # Dark mode state
├── models/                   # Data models
│   ├── game_session.dart     # Multiplayer game session
│   ├── multiplayer_guess.dart # Individual guess in shared board
│   ├── player.dart           # Player profile
│   └── wordle_result.dart    # Guess validation logic
├── screens/                  # UI screens
│   ├── game_mode_screen.dart # Main menu
│   ├── lobby_screen.dart     # Multiplayer lobby
│   └── multiplayer_game_screen.dart # Game UI
├── services/                 # Business logic
│   ├── firebase_service.dart # Firebase operations
│   └── name_generator_service.dart # Wacky name generation
└── widgets/                  # Reusable components
    ├── game_result_dialog.dart
    ├── multiplayer_guess_row.dart
    └── wordle_guess_row.dart
```

### Key Design Patterns

#### Provider Pattern
State management using the Provider package for reactive UI updates:
- `GuessProvider`: Manages single-player game state
- `MultiplayerProvider`: Manages multiplayer sessions and real-time updates
- `ThemeProvider`: Manages dark mode preferences

#### Service Layer
Separation of concerns with dedicated service classes:
- `FirebaseService`: Handles all Firebase operations (auth, Firestore)
- `NameGeneratorService`: Generates fun player names

#### Real-time Synchronization
Firestore snapshots for live game updates:
```dart
_firebaseService.getGameSession(gameId).listen((gameSession) {
  // UI automatically updates when game state changes
});
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Firebase account
- Dart 3.0+

### Firebase Setup

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project
   - Enable Firestore Database
   - Enable Anonymous Authentication

2. **Configure Firebase for Flutter**
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase
   flutterfire configure
   ```

3. **Create Configuration Files**
   
   Create `lib/firebase_options.dart` (example):
   ```dart
   import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
   import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

   class DefaultFirebaseOptions {
     static FirebaseOptions get currentPlatform {
       if (kIsWeb) {
         return web;
       }
       switch (defaultTargetPlatform) {
         case TargetPlatform.android:
           return android;
         case TargetPlatform.iOS:
           return ios;
         default:
           throw UnsupportedError('Unsupported platform');
       }
     }

     static const FirebaseOptions web = FirebaseOptions(
       apiKey: 'YOUR_WEB_API_KEY',
       appId: 'YOUR_WEB_APP_ID',
       messagingSenderId: 'YOUR_SENDER_ID',
       projectId: 'YOUR_PROJECT_ID',
       authDomain: 'YOUR_AUTH_DOMAIN',
       storageBucket: 'YOUR_STORAGE_BUCKET',
     );

     // Add android and ios configurations
   }
   ```

4. **Deploy Firestore Security Rules**
   ```bash
   firebase deploy --only firestore:rules
   ```

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/wordle_clone.git
   cd wordle_clone
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (see Firebase Setup above)

4. **Run the app**
   ```bash
   # Web
   flutter run -d chrome
   
   # Android
   flutter run -d android
   
   # iOS
   flutter run -d ios
   ```

## 🔒 Security

### Firestore Security Rules
The project includes security rules in `firestore.rules`:
- Users can only read/write their own profile
- Game sessions are protected by player membership
- Authenticated users required for all operations

### Environment Variables
Sensitive configuration is stored in files excluded from version control:
- `lib/firebase_options.dart` - Firebase API keys
- `android/app/google-services.json` - Android config
- `ios/Runner/GoogleService-Info.plist` - iOS config

**Never commit these files to version control!**

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.2
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
  url_launcher: ^6.2.0
```

## 🎯 Future Enhancements

- [ ] Persistent theme preference (SharedPreferences)
- [ ] Player statistics and leaderboards
- [ ] In-game chat
- [ ] Spectator mode
- [ ] Custom word lists
- [ ] Game replay/history

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Author

**James Perih @ Four and A Half Giraffes, Ltd.**

Another small project built with ❤️

- Website: [www.fourandahalfgiraffes.ca](https://www.fourandahalfgiraffes.ca/)
- Tagline: *Building Small, Useful Things for Your Business*

## 🙏 Acknowledgments

- Original Wordle game by Josh Wardle
- Flutter and Firebase teams for excellent documentation
- The open-source community

---

*This is a demonstration project showcasing Flutter, Firebase, and real-time multiplayer game development.*
