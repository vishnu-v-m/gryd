# Changelog

All notable changes to **Gryd** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/).

---

## [1.3.0] - 2026-12-25

### Added
- **Favourites (Native Platforms):**
  - Pastel heart toggle (`Icons.favorite_rounded` / `Icons.favorite_border_rounded`) in the top editor toolbar when an image is open (`#F2A6B3` dark / `#E07A8D` light).
  - Lightweight cached PNG thumbnails (max 320 px) rendered from the decoded `ui.Image` preview texture and stored under `<ApplicationSupportDirectory>/favorite_thumbs/`.
  - **Favourites** browser (`FavoritesScreen`) accessible from the **Homepage** and the **Open** menu, featuring a **Grid / List view** toggle with cached thumbnails.
  - Missing-file detection when tapping a favourite, prompting the user to **Keep** or **Remove** the entry.
  - **Manage Favourites** in **Settings** opening directly in multi-select mode (with Select All / Deselect All and bulk removal that cleans up cached thumbnail files).
- **Close Photo Action:** Added a leading `×` (**Close photo**) button in the top `AppBar` when an image is open to dispose the active texture, exit crop/fullscreen mode, and return to the default landing screen.
- **Version History:** Added `CHANGELOG.md` covering all releases from `v1.0.0`.

### Changed
- **Favourites List Metadata:** Hidden temporary OS `/cache/` and `/tmp/` paths from the Favourites list view subtitle so mobile users see clean image metadata (dimensions and format) while desktop continues to display real file paths.
- **Documentation:** Updated `README.md` with Web App (GitHub Pages), Favourites, Recent Files, Web Worker export, and updated project structure / CI details.

---

## [1.2.1] - 2026-12-25

### Fixed
- **Widget Test:** Scrolled the About tile into view via `tester.ensureVisible` in `test/widget_test.dart` before tapping it after the addition of the **Clear Recent Files** button in `SettingsDialog`.

---

## [1.2.0] - 2026-12-25

### Added
- **Recent Files History (Native Platforms):**
  - Persists up to **5** recently opened reference images locally via `SharedPreferences` (`gryd_recent_files_v1`).
  - Displays a **Recent** section on the empty homescreen workspace with filename, dimensions, format, and path (hidden on Web).
  - Tapping a recent item checks `PlatformFileIo.exists` before loading; if missing, asks whether to **Keep** or **Remove** it from recents.
  - Long-press any item on the homescreen to remove it individually.
  - Added **Clear Recent Files** button (showing current item count) in **Settings**.
- Added `PlatformFileIo.exists` for cross-platform file existence checks without leaking `dart:io` into UI or Web.

---

## [1.1.6] - 2026-12-21

### Performance
- **Web Worker Export:** Added `web/export_worker.js` using `createImageBitmap` and `OffscreenCanvas` to offload PNG/JPEG decoding, transforms, resizing, BT.709 grayscale, vector grid/label rendering, and encoding off the browser UI thread with live stage-by-stage progress updates and instant cancellation via `worker.terminate()`.
- Added conditional `WebExportWorker` JS-interop facade (`dart:js_interop` / `package:web`) with zero impact on native platforms.

### Fixed
- Routed all fallback export stage updates and errors through `emitProgress` with event-loop yields (`16 ms`) so BMP and WebP Lossless exports keep the progress bar responsive on Web.
- Deferred blob URL revocation by 5 seconds in `platform_file_io_web.dart` so browsers finish starting large downloads.

---

## [1.1.5] - 2026-12-20

### Fixed
- Short-circuited Web export before constructing `ReceivePort()` or `Isolate` in `ImageExportService` to prevent runtime crashes on Web.
- Made `_ExportIsolatePayload.sendPort` and `_emit` port nullable (`SendPort?`).
- Updated `.github/workflows/ci.yml` so `upload-pages-artifact` and `deploy_pages` run on `main`, `v*` tags, and `workflow_dispatch`.

---

## [1.1.4] - 2026-12-20

### Fixed
- Passed `-R "$GITHUB_REPOSITORY"` to `gh release` in `publish_release` (no `.git` checkout required) and added automatic release creation with `--generate-notes` if the release does not yet exist.

---

## [1.1.3] - 2026-12-20

### Fixed
- Updated `ImageExportService` to run Web exports in-process via `PlatformFileIo` instead of `Isolate.spawn` and `dart:io` `File`, triggering browser downloads for exported images.

---

## [1.1.2] - 2026-12-20

### Fixed
- Updated `test/widget_test.dart` to reference `AppConstants.appName` and `AppConstants.appVersion` instead of a hardcoded version string.

---

## [1.1.1] - 2026-12-20

### Fixed
- Added `web` as a direct dependency in `pubspec.yaml` to satisfy the `depend_on_referenced_packages` lint in `flutter analyze`.

---

## [1.1.0] - 2026-12-20

### Added
- **Web App & GitHub Pages Deployment:**
  - Added `PlatformFileIo` abstraction (`_io.dart`, `_web.dart`, `_stub.dart`) and in-memory `ImageSourceStore` for Web file picking and drag-and-drop without impacting native IO.
  - Updated Web-only copy in `AboutDialog` and `EmptyWorkspace` with copyable links to the GitHub Releases page (for 100% offline native downloads) and GitHub's privacy policy (for GitHub Pages hosting).
  - Added `build_web` (`--base-href "/gryd/"`) and `deploy_pages` jobs to `.github/workflows/ci.yml`.
- **Unified Release Artifacts CI:**
  - Packaged and uploaded build artifacts for **Android** (`android-gryd-{version}.apk`), **Windows** (`windows-gryd-{version}.zip` and Inno Setup `windows-gryd-{version}-setup.exe`), **Linux** (`linux-gryd-{version}.tar.gz`), **macOS** (`macos-gryd-{version}.zip`), **iOS** (`ios-gryd-{version}.zip`), and **Web** (`web-gryd-{version}.zip`).
  - Unified release publishing in `publish_release` to attach all platform artifacts on `v*` tag pushes.

### Fixed
- Fixed Web drag-and-drop extension validation by checking `file.name` (since Web `blob:` URLs lack file extensions).
- Added `NSPhotoLibraryUsageDescription` to `ios/Runner/Info.plist` for `image_picker` `requestFullMetadata: true`.

---

## [1.0.0] - Initial Release

### Added
- Cross-platform offline-first, privacy-first reference grid studio built with Flutter, Material 3, and Impeller for **Android, iOS, Windows, Linux, and macOS**.
- Zero data collection, zero ads, no `INTERNET` or broad `READ_MEDIA_IMAGES` permissions; system Photo Picker, SAF, PHPicker, and native desktop Open/Save dialogs.
- Adaptive mobile (bottom sheets) and desktop/tablet (collapsible 320 px inspector, drag-and-drop, keyboard shortcuts, fullscreen studio mode) layouts with System, Light, Dark, **AMOLED Black**, and Dynamic Color themes.
- Precision GPU `CustomPainter` vector grid engine with Square Cells / Rows×Columns modes, Screen-Space / Image-Space stroke modes, 5×5 and 10×10 sub-grids, independent sub-grid colors, diagonals, and optional coordinate labels.
- Non-destructive interactive crop overlay (aspect-ratio lock, live pixel badge), 90° and fine-angle (`-45°` to `+45°`) rotation, BT.709 Black & White preview, and 60-step Undo/Redo history.
- Paper size presets (ISO A1–A6, US Letter/Legal/Tabloid, Original, Custom) with orientation swap, DPI (`72`–`600`), Fit Modes (`Contain`/`Cover`/`Stretch`), and extreme-MP memory guardrail.
- Header-only metadata reader (JPEG EXIF, PNG, WebP, BMP), bounded LRU tile cache, and background `Isolate` lossless exporter (**PNG**, **WebP Lossless**, **BMP**, **JPEG**) with progress reporting and cancellation.
- Windows Inno Setup installer script (`windows/installer/gryd.iss`), MIT License, signing configuration, and GitHub Actions CI (including GTK3/X11 native deps and macOS/iOS release uploads).
