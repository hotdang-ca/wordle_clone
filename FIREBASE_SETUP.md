# Firebase Setup Guide

Follow these steps to set up Firebase for your Wordle Clone multiplayer feature.

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or "Create a project"
3. Enter project name: `wordle-clone-multiplayer` (or your preferred name)
4. Disable Google Analytics (optional for this project)
5. Click "Create project"

## Step 2: Install FlutterFire CLI

The FlutterFire CLI makes it easy to configure Firebase for all platforms.

```bash
# Install FlutterFire CLI globally
dart pub global activate flutterfire_cli

# Verify installation
flutterfire --version
```

## Step 3: Configure Firebase for Flutter

Run this command from your project root:

```bash
flutterfire configure
```

This will:
- Prompt you to select your Firebase project
- Ask which platforms to support (select Web, iOS, Android as needed)
- Generate `lib/firebase_options.dart` with all configuration
- Update platform-specific files automatically

**Important**: When prompted, select the Firebase project you created in Step 1.

## Step 4: Enable Authentication

1. In Firebase Console, go to your project
2. Click "Authentication" in the left sidebar
3. Click "Get started"
4. Go to "Sign-in method" tab
5. Enable "Anonymous" authentication
6. Click "Save"

## Step 5: Enable Firestore Database

1. In Firebase Console, click "Firestore Database" in the left sidebar
2. Click "Create database"
3. Select "Start in test mode" (we'll add security rules later)
4. Choose a location (select closest to your users)
5. Click "Enable"

## Step 6: Verify Setup

After running `flutterfire configure`, you should see:
- ✅ `lib/firebase_options.dart` file created
- ✅ Platform-specific config files updated

## Next Steps

Once you've completed these steps, I'll:
1. Initialize Firebase in the app
2. Implement authentication
3. Create data models for multiplayer games

---

**Need Help?**
- FlutterFire CLI not found? Make sure `~/.pub-cache/bin` is in your PATH
- Can't select project? Make sure you're logged in: `firebase login`
