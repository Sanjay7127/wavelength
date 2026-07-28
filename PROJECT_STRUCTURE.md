# Project Structure

```
.
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── theme/app_theme.dart
│   │   ├── routing/app_router.dart
│   │   ├── constants/app_constants.dart
│   │   └── utils/formatters.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── playlist.dart
│   │   │   └── song_extensions.dart
│   │   └── local_db/
│   │       ├── app_database.dart
│   │       ├── playlists_dao.dart
│   │       ├── favorites_dao.dart
│   │       └── history_dao.dart
│   ├── features/
│   │   ├── library/
│   │   │   ├── providers/
│   │   │   │   ├── library_provider.dart
│   │   │   │   ├── favorites_provider.dart
│   │   │   │   ├── playlists_provider.dart
│   │   │   │   └── history_provider.dart
│   │   │   ├── screens/
│   │   │   │   ├── home_screen.dart
│   │   │   │   ├── library_screen.dart
│   │   │   │   ├── search_screen.dart
│   │   │   │   ├── album_detail_screen.dart
│   │   │   │   ├── artist_detail_screen.dart
│   │   │   │   ├── playlist_detail_screen.dart
│   │   │   │   └── favorites_screen.dart
│   │   │   └── widgets/
│   │   │       ├── song_tile.dart
│   │   │       ├── add_to_playlist_sheet.dart
│   │   │       └── create_playlist_sheet.dart
│   │   ├── player/
│   │   │   ├── providers/
│   │   │   │   ├── player_provider.dart
│   │   │   │   └── sleep_timer_provider.dart
│   │   │   ├── screens/
│   │   │   │   ├── now_playing_screen.dart
│   │   │   │   ├── queue_screen.dart
│   │   │   │   ├── equalizer_screen.dart
│   │   │   │   └── sleep_timer_sheet.dart
│   │   │   └── widgets/
│   │   │       ├── mini_player.dart
│   │   │       └── seek_bar.dart
│   │   ├── settings/
│   │   │   ├── providers/theme_mode_provider.dart
│   │   │   └── screens/
│   │   │       ├── settings_screen.dart
│   │   │       └── about_screen.dart
│   │   └── onboarding/
│   │       └── screens/permission_screen.dart
│   └── shared/widgets/
│       ├── app_shell.dart
│       ├── artwork.dart
│       ├── section_header.dart
│       └── state_views.dart
│
├── assets/branding/          icon.png, icon_foreground.png (adaptive icon)
├── android/                  Android project (applicationId com.wavelength.player)
├── ios/                       iOS project (bundle id com.wavelength.player)
├── test/formatters_test.dart
│
├── AUDIT_REPORT.md            What was removed, and why
├── ARCHITECTURE.md            How the app is structured and why
├── ATTRIBUTION.md              License lineage and what's original vs. inherited
├── PROJECT_STRUCTURE.md        This file
├── README.md
├── CHANGELOG.md
└── LICENSE                     Unmodified MIT license (original copyright preserved)
```

## Where to look for X

| I want to... | Look in |
|---|---|
| Change the color scheme | `lib/core/theme/app_theme.dart` |
| Add a new screen/route | `lib/core/routing/app_router.dart` + the relevant `features/*/screens/` |
| Change how songs are queried from the device | `lib/features/library/providers/library_provider.dart` |
| Change playback behavior (shuffle, repeat, queue) | `lib/features/player/providers/player_provider.dart` |
| Add a new local-database table | `lib/data/local_db/app_database.dart` (schema) + a new DAO |
| Change the bottom navigation | `lib/shared/widgets/app_shell.dart` |
| Change the app icon | `assets/branding/icon.png` / `icon_foreground.png`, then `dart run flutter_launcher_icons` |
