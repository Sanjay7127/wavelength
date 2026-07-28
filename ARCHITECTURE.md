# Architecture

Wavelength is a local-first Flutter app: it reads the device's media
library, plays files, and remembers playlists/favorites/history in a
local database. There is no backend, no network client, and no remote
data model.

## Layers

```
lib/
├── main.dart              Entry point: init just_audio_background, run app
├── app.dart                MaterialApp.router + theme + dynamic color
│
├── core/                   Cross-cutting, feature-agnostic code
│   ├── theme/               Material 3 ColorScheme + ThemeData (light/dark)
│   ├── routing/              go_router configuration + permission redirect
│   ├── constants/            App-wide constants (spacing, durations, links)
│   └── utils/                 Pure formatting helpers (duration, relative time)
│
├── data/                   Local persistence, no feature-specific UI
│   ├── models/               Playlist model, SongModel display extensions
│   └── local_db/              sqflite schema + DAOs (playlists, favorites, history)
│
├── features/               One folder per user-facing capability
│   ├── library/               Scanning the device library, browsing it
│   │   ├── providers/           Riverpod state: library scan, favorites,
│   │   │                        playlists, recently played
│   │   ├── screens/             Home, Library (tabs), Search, Album/Artist/
│   │   │                        Playlist/Favorites detail
│   │   └── widgets/              SongTile, add/create playlist sheets
│   │
│   ├── player/                Playback engine and its UI
│   │   ├── providers/           PlayerNotifier (wraps just_audio AudioPlayer),
│   │   │                        sleep timer
│   │   ├── screens/             Now Playing, Queue, Equalizer
│   │   └── widgets/              Mini player, seek bar
│   │
│   ├── settings/               Theme mode, library view mode, About
│   └── onboarding/              First-run storage-permission screen
│
└── shared/widgets/          Reusable, feature-agnostic UI
    ├── app_shell.dart          Bottom nav + mini player host (the
    │                           StatefulShellRoute branch container)
    ├── artwork.dart             Cover art with a themed fallback
    ├── section_header.dart
    └── state_views.dart         Empty / loading / error state widgets
```

This mirrors a fairly standard "feature-first" Flutter structure: `core`
and `data` are shared foundations; each `features/*` folder owns its own
providers/screens/widgets and only reaches into another feature's
providers when it genuinely needs to (e.g. the player records history via
`recentlyPlayedProvider`, a library-feature provider).

## State management

**Riverpod**, hand-written `Notifier`/`AsyncNotifier` subclasses — no
`riverpod_generator` code generation. This was a deliberate simplification
over the original project (which had `build_runner` + `riverpod_generator`
+ `json_serializable` in its dev toolchain): a project this size doesn't
need generated providers, and removing the generation step means
`flutter pub get` is the only thing you run before `flutter run` — no
watch process, no generated `.g.dart` files to keep in sync.

Key providers:

| Provider | Responsibility |
|---|---|
| `libraryProvider` | Requests permission, queries MediaStore via `on_audio_query`, holds songs/albums/artists |
| `playerProvider` | Owns the single `AudioPlayer`, queue, shuffle/repeat, and exposes the `AndroidEqualizer` |
| `favoritesProvider` | Favorited song ids, backed by sqflite |
| `playlistsProvider` | User playlists (`AsyncNotifier`), backed by sqflite |
| `recentlyPlayedProvider` | Play history, backed by sqflite |
| `sleepTimerProvider` | Countdown or "end of track" pause |
| `themeModeProvider` / `libraryViewModeProvider` | Persisted UI preferences (`shared_preferences`) |

High-frequency data (playback position) deliberately lives **outside**
`playerProvider`'s state — the seek bar and mini player read
`player.positionStream` directly via `StreamBuilder`, so a moving seek bar
only rebuilds itself, not every screen watching `playerProvider`.

## Routing

`go_router` with a `StatefulShellRoute.indexedStack` for the four bottom
tabs (Home, Library, Search, Settings), so each tab keeps its own
navigation stack and scroll position when you switch away and back. The
Now Playing screen is a full-screen route pushed on top
(`fullscreenDialog: true`), with Queue and Equalizer nested under it.

A `redirect` callback watches `libraryProvider`'s permission state and
routes to `/permission` whenever storage/audio permission isn't granted —
there's no way to reach the rest of the app without it, since there would
be nothing to show.

## Playback

`just_audio` + `just_audio_background` (which brings in `audio_service`
transitively for the lock-screen/notification media controls). The
equalizer is a **real** `AndroidEqualizer` wired into the player's
`AudioPipeline` — not a placeholder UI — with 5 live frequency bands you
can drag; it degrades to an explanatory message on non-Android platforms
since just_audio doesn't expose an equivalent iOS/desktop API.

## Local library access

`on_audio_query` talks to Android's `MediaStore` (and the iOS Photos-style
media API) to enumerate audio already on the device — no filesystem
scanning, no network. `QueryArtworkWidget` (from the same package) reads
embedded/album art directly from the OS's media store.

## Persistence

A single `sqflite` database (`wavelength.db`) with three tables:
`playlists` / `playlist_songs`, `favorites`, and `history`. All three
store only integers (MediaStore song ids) and timestamps — never a copy
of the audio or its metadata, which is always re-resolved against the
live library scan.

## Theming

Material 3, seeded from a teal/ocean color (`#00838F`), with
`dynamic_color` layered on top so the app adopts the device wallpaper's
Material You palette when available, falling back to the static
teal/ocean `ColorScheme` otherwise. Both light and dark variants are
fully specified in `core/theme/app_theme.dart`.
