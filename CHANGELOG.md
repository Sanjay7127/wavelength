# Changelog

All notable changes to Wavelength are documented here. Dates use YYYY-MM-DD.

This changelog starts fresh at `1.0.0`. History before this point belongs to the project this
repository was forked from (SpotiFLAC Mobile); see [`AUDIT_REPORT.md`](AUDIT_REPORT.md) and
[`ATTRIBUTION.md`](ATTRIBUTION.md) for that lineage and why it isn't continued here.

## [1.0.0] - 2026-07-28

Complete rewrite and rebrand. Wavelength replaces a Spotify/Deezer FLAC downloader with an
offline-first local music player and library manager. Nothing from the previous application's
download pipeline remains.

### Removed

- The entire Go backend (`go_backend/`, 96 files) that matched and downloaded tracks from
  Spotify/Deezer/Tidal/Qobuz/Amazon Music.
- The native Android download bridge (`DownloadService.kt`, `NativeDownloadFinalizer.kt`,
  `SafDownloadHandler.kt`) and its `gomobile`-built `.aar`.
- The extension marketplace (installable third-party download providers, OAuth/PKCE flows,
  provider priority settings).
- Spotify/Deezer/Tidal/YouTube Music deep-link handling and shared-link ingestion.
- FFmpeg-based audio conversion pipeline.
- The APK self-updater and its `FileProvider`/install-package permission.
- The entire previous `lib/` tree (163 files) and its 18-language localization set.

Full itemized list in [`AUDIT_REPORT.md`](AUDIT_REPORT.md).

### Added

- Local library scanning (songs/albums/artists) via `on_audio_query`, backed by MediaStore —
  no network access anywhere in the app.
- Full playback engine on `just_audio` + `just_audio_background`: queue, shuffle, repeat modes,
  background/lock-screen controls, drag-to-reorder queue.
- A real 5-band `AndroidEqualizer`, wired into the playback pipeline.
- Sleep timer (fixed duration or "end of track").
- Playlists, favorites, and recently-played history, all backed by a local `sqflite` database.
- Home dashboard, tabbed Library (Songs/Albums/Artists/Playlists), local-only Search, Album/Artist/
  Playlist detail screens, Queue screen, Settings, About.
- Material 3 theming with a teal/ocean palette, full light/dark support, and Material You dynamic
  color.
- New app icon, adaptive icon, and branding throughout.
- New package identifiers: `com.wavelength.player` (Android), `com.wavelength.player` (iOS bundle
  id).

### Changed

- `flutter_riverpod` moved to hand-written `Notifier`/`AsyncNotifier` providers; the
  `riverpod_generator`/`build_runner`/`json_serializable` codegen toolchain was dropped entirely.
- Android `sourceCompatibility`/`jvmTarget` lowered from `VERSION_25` to `VERSION_17` for
  broader toolchain compatibility.

### Fixed (during this rewrite's own verification pass)

- `JustAudioBackground.init` was called with an invalid parameter combination
  (`androidNotificationOngoing: true` with `androidStopForegroundOnPause: false`), which crashed
  the app on every launch.
- `MainActivity` needed to extend `AudioServiceFragmentActivity` (not a plain `FlutterActivity`)
  for `just_audio_background`'s background isolate to bind correctly.
- The `AudioService` `<service>` and `MediaButtonReceiver` manifest entries were missing after
  the manifest rewrite, causing a runtime "Unable to bind to AudioService" crash.
- The Now Playing screen could overflow on short/constrained viewports (e.g. landscape or
  split-screen); it's now wrapped in a scrollable, height-aware layout instead of a fixed
  `Column` + `Spacer`.
