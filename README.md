# 🎵 Melodify - Music Streaming App

A production-level cross-platform music streaming application built with Flutter. Connected to the **iTunes Search API** for real song data, with a modern dark theme UI inspired by Spotify and YouTube Music, and clean architecture ready for any backend swap.

![Flutter](https://img.shields.io/badge/Flutter-3.29-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.11-blue?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### 🎧 Music Playback
- **Real songs from iTunes** — search and play 30-second previews from Apple's catalog
- **Background playback** — music continues when app is minimized or screen is off
- **Notification media controls** — play/pause/next/previous in the notification bar & lock screen
- Play, Pause, Next, Previous controls
- Repeat modes (Off / One / All)
- Shuffle mode
- Playback speed control (0.5x to 2.0x)
- Seek via progress bar

### 🔍 Search
- **Real-time iTunes search** — search Apple's music catalog by song, artist, or album
- Dynamic search with debounce (respects iTunes API rate limits)
- Category browsing chips for genre exploration
- High-resolution album artwork (600x600)

### 🎨 Player UI
- Full-screen player with:
  - Album artwork with shadow effects & subtle pulse animation
  - Song title & artist
  - Seek progress bar with time stamps
  - All playback controls
  - Speed control picker
  - Lyrics toggle button
  - Queue viewer
  - Favorite toggle

### 📝 Lyrics
- Synced lyrics with auto-scroll
- Tap any line to seek to that position
- Smooth gradient fade at edges
- Current line highlighting
- *(Note: iTunes doesn't provide lyrics — placeholder shown. Connect Musixmatch API for real lyrics)*

### ❤️ Playlist & Favorites
- Add/remove songs to favorites
- Create custom playlists
- Add/remove songs from playlists
- Local persistent storage via Hive
- Playlist detail view with "Play All"

### 🏠 Home Screen
- Time-based greeting
- **Trending Now** — real most-played songs from Apple Charts
- **Recommended** — curated mix from iTunes search across genres
- **Recently Played** — locally stored play history
- Song action bottom sheets

### 🔔 Background & Notifications
- Music continues playing when:
  - Switching between apps
  - Screen is off / phone is locked
- Media notification with play/pause/next/previous controls
- Lock screen media controls (iOS & Android)
- Hardware media button support (headset controls)

### 🎨 UI/UX Design
- **Theme**: Red, Black, White modern dark theme
- Google Fonts (Outfit) typography
- Shimmer loading states
- Smooth page transitions with slide-up animation
- Mini player at bottom with progress
- Bottom navigation (Home / Search / Library)
- Responsive for all screen sizes

## 🌐 API Integration

### iTunes Search API (Free, No Auth Required)

| Endpoint | Purpose |
|----------|---------|
| `itunes.apple.com/search` | Song search by query (title, artist, album) |
| `itunes.apple.com/lookup` | Batch lookup songs by track ID |
| `rss.applemarketingtools.com/api/v2/.../most-played` | Top/trending songs chart |

**Key fields used:**
- `previewUrl` — 30-second AAC audio preview (legal, provided by Apple)
- `artworkUrl100` — upgraded to 600x600 for HD display
- `trackName`, `artistName`, `collectionName` — song metadata
- `trackTimeMillis` — duration

**Rate limit:** ~20 requests/min per IP. The app uses debounced search to respect this.

## 🏗️ Architecture

```
lib/
├── core/                   # App-wide utilities
│   ├── constants/          # String constants
│   ├── theme/              # Colors, theme data
│   ├── utils/              # Helpers
│   └── widgets/            # Core widgets (extensible)
├── data/                   # Data layer
│   ├── datasources/
│   │   ├── local/          # Hive storage
│   │   └── remote/         # iTunes API + Mock data source
│   ├── models/             # Data models (serialization)
│   ├── repositories/       # Repository implementations
│   └── services/           # Audio player + background service
├── domain/                 # Domain layer
│   ├── entities/           # Song, Playlist, LyricLine
│   ├── repositories/       # Abstract interfaces
│   └── usecases/           # Business logic (extensible)
└── presentation/           # UI layer
    ├── providers/          # Riverpod providers
    ├── screens/            # All screens
    │   ├── home/
    │   ├── search/
    │   ├── library/
    │   └── player/
    └── widgets/            # Reusable widgets
```

### Key Patterns
- **Clean Architecture** (Data / Domain / Presentation)
- **Repository Pattern** — easily swap iTunes for Spotify, YouTube Music, etc.
- **Riverpod** for state management & dependency injection
- **audio_service** for OS-level background playback integration
- **ChangeNotifier** wrapper for audio player state

## 🚀 Setup & Run

### Prerequisites
- Flutter SDK 3.29+ ([install guide](https://docs.flutter.dev/get-started/install))
- Android Studio or VS Code with Flutter extensions
- An Android emulator or physical device
- **Internet connection** (required for iTunes API)

### Installation

```bash
# 1. Navigate to the project
cd melodify

# 2. Get dependencies
flutter pub get

# 3. Run on a connected device/emulator
flutter run
```

### Running on Android
```bash
flutter run -d android
```

### Running on iOS (macOS only)
```bash
cd ios && pod install && cd ..
flutter run -d ios
```

### Build for Release
```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle

# iOS (macOS only)
flutter build ios --release
```

## 🔧 Configuration

### Swapping the Backend
The app uses the **Repository Pattern**, making it easy to swap APIs:

1. Create a new data source (e.g., `SpotifyDataSource`) with the same methods as `ITunesDataSource`
2. Update `music_repository_impl.dart` to use your new data source
3. Update the provider in `app_providers.dart`
4. The domain and presentation layers remain completely unchanged

### Adding Full-Length Playback
iTunes only provides 30-second previews. To play full songs:
1. Replace the `previewUrl` with a full streaming URL from your own backend
2. The `just_audio` package supports MP3, AAC, OGG, HLS, and DASH streams

### Adding Real Lyrics
Connect a lyrics API like [Musixmatch](https://developer.musixmatch.com/) or [Lyrics.ovh](https://lyricsovh.docs.apiary.io/):
1. Implement the API calls in `ITunesDataSource.getLyrics()`
2. Return synced `LyricLine` objects with timestamps

## 📱 Supported Platforms
- ✅ Android 5.0+
- ✅ iOS 12.0+

## 🛠️ Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.29+ |
| Language | Dart 3.11+ |
| Music API | iTunes Search API (free) |
| State Management | Riverpod |
| Audio | just_audio + audio_service |
| HTTP Client | http (Dart) |
| Local Storage | Hive |
| Image Caching | cached_network_image |
| Fonts | Google Fonts (Outfit) |
| Architecture | Clean Architecture + MVVM |

## 📄 License
MIT License — feel free to use this as a starting point for your own music app.
