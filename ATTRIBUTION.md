# Attribution

Wavelength is a derivative work. This file documents where it came from,
what was kept, what was removed, and what license obligations apply.

## Origin

This repository began as a fork of **SpotiFLAC Mobile**
(github.com/zarzet/SpotiFLAC-Mobile / github.com/spotiflacapp/SpotiFLAC-Mobile),
© 2026 zarzet, licensed under the [MIT License](LICENSE).

SpotiFLAC Mobile was a Spotify-to-FLAC downloader: it matched tracks against
third-party catalogs (Deezer, Tidal, Qobuz, Amazon Music, and installable
"extensions" for others) and downloaded audio the user did not otherwise
have rights to, using an embedded Go backend (`go_backend/`) bound into the
Android app via `gomobile`.

## What changed

Wavelength repurposes the repository into a different kind of application:
an **offline audio player and personal library manager** for files the user
already owns and already has stored on their device. It has no network
client, no download pipeline, and no concept of a remote music catalog.

Concretely:

- **Removed entirely**: the Go backend (94 files), the native Android
  download bridge (`DownloadService.kt`, `NativeDownloadFinalizer.kt`,
  `SafDownloadHandler.kt`), the extension marketplace, Deezer/Spotify/Tidal
  matching and deep-link handling, CSV/backup import tied to download
  history, the APK self-updater, and the entire prior `lib/` tree (163
  files) built around that pipeline. See `AUDIT_REPORT.md` for the full,
  itemized list.
- **Rewritten from scratch**: every screen, provider, and service in the
  current `lib/` tree. None of it is copied from the original app's `lib/`
  — the UI, state management, routing, and local-library/playback logic
  here are new code written for this project, using `on_audio_query` /
  `just_audio` to read and play files already on the device instead of
  downloading them.
- **Kept**: the project's git history and its MIT license terms, in
  compliance with the license's requirement to preserve the copyright and
  permission notice in copies of the software.
- **Rebranded**: name, package/bundle identifiers, icon, splash screen,
  color scheme, and typography are all original to Wavelength (see
  `PROJECT_STRUCTURE.md` and `ARCHITECTURE.md`).

## License compliance

The original MIT License (see [`LICENSE`](LICENSE)) is preserved unmodified,
crediting the original copyright holder. MIT permits modification,
relicensing of your own contributions, and redistribution, provided the
original copyright notice and permission notice remain included — which
they do, in `LICENSE`, unchanged.

New code written for Wavelength is offered under the same MIT terms as the
rest of the repository, for consistency, without altering the original
notice.
