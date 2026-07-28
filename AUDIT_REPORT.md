# Audit Report

This document records the state of the repository before this rewrite,
what was found during the audit, and every component removed or replaced
as a result. It exists so the removal is auditable rather than just
asserted.

## 1. What the repository was

**SpotiFLAC Mobile** (`name: spotiflac_android`, v4.7.1) was a Flutter +
Go application that:

- Matched a Spotify track/album/playlist URL (or a shared link from
  Deezer, Tidal, or YouTube Music) against third-party catalog APIs.
- Downloaded the corresponding audio as FLAC through an embedded Go
  backend (`go_backend/`, 94 files) compiled to native code via
  `gomobile` and bound into the Android app as `gobackend.aar`.
- Supported an **extension marketplace** (`repo_tab.dart`,
  `extension_provider.dart`, `store_provider.dart`, and the
  `settings/extensions_page.dart` family) that let users install
  additional third-party download providers, each with its own OAuth
  flow (`extension_auth_launcher.dart`, PKCE deep-link callbacks in
  `AndroidManifest.xml`).
- Registered deep links and intent filters for `open.spotify.com`,
  `deezer.com`, `tidal.com`, and `music.youtube.com`, plus a generic
  "share text" intent filter, so links shared from those apps would open
  directly into the downloader.

License: MIT, © 2026 zarzet. See [`ATTRIBUTION.md`](ATTRIBUTION.md) for
how that license is honored in this rewrite.

## 2. Why it was removed

Downloading commercially released, copyrighted audio from Spotify (or
matching/re-sourcing it from Deezer/Tidal/YouTube Music) without a license
to do so is copyright infringement and a breach of those services' terms
of use, regardless of the technical mechanism (direct extraction vs.
cross-service matching). Continuing to build on, "polish," or extend that
pipeline was not something this project could do. Instead, the repository
was converted into a different application: **Wavelength**, an offline
player and library manager for audio files the user already has on their
device. It has no network client and cannot download anything from
anywhere.

## 3. What was removed

**287 files deleted, ~347,000 lines removed.** Full list in git history
(`git log --diff-filter=D`); summarized by area below.

### Go backend — 96 files, entirely removed
`go_backend/` in full: Spotify/Deezer track matching, FLAC/AC4 extraction
and tagging (`ape_tags.go`, `audio_metadata.go`, `ac4_metadata.go`,
`cover.go`), cross-extension share protocol, cue sheet parsing, and their
test suites. This was the actual download/extraction engine and the
biggest single piece of infringing functionality.

### Native Android download bridge — 4 files, entirely removed
- `MainActivity.kt` (3,752 lines) — method channel to the Go backend,
  replaced with a 3-line stock `FlutterActivity`.
- `DownloadService.kt` (1,436 lines) — foreground download service.
- `NativeDownloadFinalizer.kt` (2,247 lines) — post-processing of
  downloaded files (tagging, moving into place).
- `SafDownloadHandler.kt` (496 lines) — Storage Access Framework handling
  for saving downloaded files.

### Flutter app (`lib/`) — 163 of ~163 files removed (100%)
The entire previous `lib/` tree was removed rather than partially
salvaged. Notable categories:

- **Download orchestration**: `download_queue_provider.dart`,
  `download_request_payload.dart`, `local_track_redownload_service.dart`,
  `apk_downloader.dart` (self-updater), `share_intent_service.dart`
  (received shared Spotify/Deezer links).
- **Extension marketplace**: `extension_provider.dart`,
  `store_provider.dart`, `explore_provider.dart`, `repo_tab.dart`,
  `screens/store/`, `settings/extensions_page.dart`,
  `settings/extension_detail_page.dart`,
  `settings/download_fallback_extensions_page.dart`,
  `settings/provider_priority_page.dart`,
  `settings/metadata_provider_priority_page.dart`,
  `settings/lyrics_provider_priority_page.dart`,
  `extension_auth_launcher.dart`, `cross_extension_share_service.dart`,
  `cross_extension_share_sheet.dart`.
- **Remote metadata/lyrics scraping used to drive downloads**:
  `app_remote_config_service.dart`, `lyrics_metadata_helper.dart`,
  `downloaded_embedded_cover_resolver.dart`.
- **Download-shaped UI**: `downloaded_album_screen.dart`,
  `home_tab.dart`/`home_tab_helpers.dart`/`home_tab_widgets.dart`,
  `queue_tab.dart` and helpers (a download queue, not a playback queue),
  `setup_screen.dart`, `tutorial_screen.dart`, `download_service_picker.dart`,
  `batch_convert_sheet.dart`, `batch_progress_dialog.dart`.
- **FFmpeg-based conversion pipeline**: `ffmpeg_service.dart`,
  `audio_conversion_utils.dart` (and the `ffmpeg_kit_flutter_new_full`
  / `com.antonkarpenko:ffmpeg-kit-full` dependencies).
- Everything else in `lib/` (models, remaining services/widgets, the
  18-language `l10n/` tree) was removed as part of the same clean cut,
  since it was written against the download-shaped data model and none
  of it applies to a local-file player. See `ARCHITECTURE.md` for what
  replaced it.

### Project/build files
- `apps.json` — AltStore/sideload manifest pointing at a GitHub release
  URL for the infringing IPA.
- `scripts/build_ios.sh` — compiled `go_backend/` to an iOS XCFramework.
- `icon.png`, `icon_android.png`, `icon_foreground_android.png`,
  `logo.svg`, `assets/images/`, `assets/readme/` — old branding/screenshots.
- `assets/fonts/GoogleSansFlex.ttf` — a Google-proprietary font of
  unclear redistribution license; dropped in favor of the Material 3
  default type scale.
- `l10n.yaml`, `crowdin.yml` — localization tooling for the removed
  18-language string set.
- `.github/ISSUE_TEMPLATE/download_issue.yml`,
  `.github/ISSUE_TEMPLATE/extension_feature_request.yml` — issue
  templates specific to the removed features.
- `test/models_and_utils_test.dart` — tested the removed download models.
- `android/app/libs/gobackend.aar` (untracked build artifact) and the
  `flatDir`/`fileTree("libs")` Gradle wiring that loaded it.

### Dependencies removed from `pubspec.yaml`
`http`, `connectivity_plus`, `cached_network_image`, `flutter_cache_manager`,
`flutter_secure_storage`, `file_picker`, `receive_sharing_intent`,
`ffmpeg_kit_flutter_new_full`, `open_filex`, `video_player`, `xml`,
`flutter_local_notifications`, `audioplayers`, `audio_service` (kept only
transitively via `just_audio_background`), `device_info_plus`,
`json_annotation`, `flutter_localizations`, `intl`, plus the codegen
toolchain (`build_runner`, `riverpod_generator`, `riverpod_lint`,
`json_serializable`) that supported them.

### Android manifest / permissions removed
`INTERNET`, `WRITE_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE`,
`REQUEST_INSTALL_PACKAGES`; all Spotify/Deezer/Tidal/YouTube Music deep
link `<intent-filter>` blocks; the `spotiflac://` OAuth PKCE callback
scheme; the `DownloadService` and `FileProvider` (APK install) entries;
`network_security_config.xml`, `file_paths.xml`, `automotive_app_desc.xml`.

## 4. What was kept

- The **MIT license** and its copyright notice, unmodified (`LICENSE`).
- The git history and repository identity (this is a continuation of the
  same repo, not a fresh `git init`).
- The general shape of a Riverpod + go_router Flutter app with a
  bottom-nav shell, a mini player, and a settings section — conceptually
  similar to the original's architecture, but none of the removed files'
  code.

## 5. Toolchain / build changes made during the audit

- `sourceCompatibility`/`jvmTarget` lowered from the original's
  `JavaVersion.VERSION_25` to `VERSION_17` (a widely available LTS,
  rather than requiring a bleeding-edge JDK to build at all).
- `compileSdk`/`targetSdk` kept at 37; `minSdk` left at Flutter's default.
- Added a small `afterEvaluate` namespace backfill in
  `android/build.gradle.kts` for one transitive plugin
  (`on_audio_query_android`) that predates AGP's mandatory `namespace`
  property — a standard, narrowly-scoped compatibility shim, not a
  removed-feature workaround.
