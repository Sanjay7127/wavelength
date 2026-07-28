<div align="center">

# 🌊 Wavelength

**A modern, offline-first music player and personal library manager for audio you already own.**

No accounts. No streaming. No downloading. Just your music, organized well.

</div>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-blue">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
  <img alt="State management" src="https://img.shields.io/badge/state-Riverpod-6741d9">
</p>

## Screenshots

<p align="center">
  <img src="assets/screenshots/permission.png" width="19%" alt="Permission screen">
  <img src="assets/screenshots/home.png" width="19%" alt="Home screen">
  <img src="assets/screenshots/library.png" width="19%" alt="Library screen">
  <img src="assets/screenshots/now_playing.png" width="19%" alt="Now Playing screen">
  <img src="assets/screenshots/settings.png" width="19%" alt="Settings screen">
</p>

*Screenshots above are from a real build running on an Android emulator — not mockups.*

## Why this exists

Wavelength began as a fork of a Spotify/Deezer FLAC downloader. That functionality has been
**entirely removed** — see [`AUDIT_REPORT.md`](AUDIT_REPORT.md) for the full list of what was
cut and why. What remains is a from-scratch rewrite: a local audio player that reads the music
you already have on your device via Android's MediaStore (or iOS's media library) and never
touches the network. See [`ATTRIBUTION.md`](ATTRIBUTION.md) for the complete lineage and license
details.

## Features

- **Library scanning** — reads songs, albums, and artists already on your device (MediaStore /
  iOS media library), no importing or file management required
- **Home dashboard** — shuffle-all, recently played, and favorites at a glance
- **Search** — instant, local-only search across songs, albums, and artists
- **Playlists** — create, rename, delete, add/remove songs, reorder
- **Favorites** — one-tap favoriting from anywhere a song appears
- **Recently played** — automatic history, with a one-tap clear
- **Full player** — seek bar, shuffle, repeat (off/one/all), queue management with drag-to-reorder
- **Mini player** — persistent playback bar with live progress, docked above navigation
- **Background playback** — lock-screen and notification media controls
- **Sleep timer** — countdown or "stop at end of track"
- **5-band equalizer** — a real, working `AndroidEqualizer`, not a placeholder
- **Material 3 theming** — teal/ocean palette with full light & dark mode, plus Material You
  dynamic color on supported devices
- **List/grid toggle** for your song library

## Architecture

Feature-first Flutter app: Riverpod (hand-written `Notifier`s, no code generation), go_router
with a `StatefulShellRoute` for the four-tab bottom navigation, `on_audio_query` for the device
library, `just_audio` + `just_audio_background` for playback, and a small `sqflite` database for
playlists/favorites/history. Full breakdown in [`ARCHITECTURE.md`](ARCHITECTURE.md); folder-by-folder
map in [`PROJECT_STRUCTURE.md`](PROJECT_STRUCTURE.md).

## Getting started

```bash
git clone https://github.com/Sanjay7127/SpotiFLAC-Mobile.git wavelength
cd wavelength
flutter pub get
flutter run
```

Requirements: Flutter 3.10+ (this repo was built/verified against Flutter 3.44), a connected
device or emulator/simulator. No API keys, no backend, no `.env` file — the app works fully
offline the moment it has permission to read your device's audio library.

To regenerate the app icon after changing `assets/branding/icon.png` or
`assets/branding/icon_foreground.png`:

```bash
dart run flutter_launcher_icons
```

## Roadmap

Ideas that didn't make this pass:

- Android Auto / media browsing integration
- Folder-based library browsing (in addition to songs/albums/artists)
- Embedded lyrics display (`.lrc` sidecar files, local only)
- Waveform seek bar
- Basic ID3 tag editor for local files
- Widget/home-screen shortcuts
- iOS-specific polish pass (this project was primarily verified on Android)

## License

MIT — see [`LICENSE`](LICENSE). This project is a derivative work; see
[`ATTRIBUTION.md`](ATTRIBUTION.md) for what was inherited vs. newly written.
