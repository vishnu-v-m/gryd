# Gryd

**Offline-first, privacy-first reference grid studio for artists.**

Gryd is a fast cross-platform Flutter app powered by **Material 3** and **Impeller** for **Android, iOS, Windows, Linux, macOS, and Web**. Load reference photos of any size, make non-destructive adjustments (crop, rotate, paper-size scaling, black & white value view), overlay razor-sharp primary and precision sub-grids (5×5 or 10×10), and export at full lossless quality directly from the original image file.

> **Web App (GitHub Pages):** [vishnu-v-m.github.io/gryd](https://vishnu-v-m.github.io/gryd/) *(download a native release for 100% offline use)*
> **Changelog:** [CHANGELOG.md](CHANGELOG.md)
> **Repository:** [github.com/vishnu-v-m/gryd](https://github.com/vishnu-v-m/gryd)
> **Issues & Feature Requests:** [github.com/vishnu-v-m/gryd/issues](https://github.com/vishnu-v-m/gryd/issues)
> **Author:** [Vishnu Vijay (@vishnu-v-m)](https://github.com/vishnu-v-m)

---

## Privacy & Non-Negotiable Principles

- **Zero Data Collection:** No analytics, telemetry, crash reporting SDKs, user accounts, or remote API calls.
- **Zero Ads:** No ad SDKs, banners, interstitials, or tracking identifiers.
- **100% Offline (Native Apps):** No `android.permission.INTERNET` and no broad `READ_MEDIA_IMAGES` permission in `AndroidManifest.xml`. Uses system Photo Picker, Storage Access Framework (SAF), PHPicker, and native desktop Open/Save dialogs. No CDN font fetching (`assets/fonts/` is reserved for locally bundled fonts). The Web app processes images strictly in-browser and is hosted on GitHub Pages under GitHub's privacy policies.
- **Non-Destructive Editing:** Source image bytes are never modified. Every adjustment lives in an immutable `EditState` snapshot with Undo/Redo history.
- **Never Screenshots the Viewport:** Export runs in a background Dart `Isolate`, reads the original source image directly from disk, applies EXIF/rotation/crop/resize/B&W, draws crisp vector grid lines scaled to the target output dimensions, and encodes losslessly.

---

## Features

- **Adaptive Cross-Platform UI (Material 3):**
  - **Mobile (Android / iOS):** Full-bleed canvas, compact top bar (Open, Undo/Redo, B&W, Wake Lock, Settings, Export), and bottom toolbar launching Material 3 modal bottom sheets (48×48 dp minimum touch targets).
  - **Desktop & Tablet (Windows / Linux / macOS / iPad):** Collapsible 320 px right-hand inspector panel (Grid, Crop, Paper), drag-and-drop import, cursor-anchored scroll-wheel zoom, spacebar+drag pan, and single-tap distraction-free fullscreen mode.
  - **Themes:** System default, Light, Dark, **AMOLED Pure Black**, and optional OS **Dynamic Color**.
- **Precision Vector Grid Engine (`CustomPainter`):**
  - Direct GPU `canvas.drawImageRect` rendering with zero offscreen `saveLayer` blur at high zoom.
  - Shares the exact transformed coordinate frame of the cropped image (zero drift).
  - **Square Cells** or explicit **Rows × Columns** mode.
  - **Screen-Space** (constant visual stroke thickness at any zoom) vs. **Image-Space** (proportional export proportions).
  - **5×5** and **10×10** precision sub-grids with independent **Sub-Grid Color** picker, thickness/opacity sliders, one-tap **Match Major**, and low-zoom auto-fade.
  - Optional cell diagonals and edge coordinate labels (`1, 2, 3…` horizontally; `A, B, C…` vertically — off by default).
  - Curated high-contrast artist colors (Red, Cyan, Black, White, Gray, Yellow) plus custom HEX/RGB picker (`flex_color_picker`).
- **Non-Destructive Crop, Rotate & Value Preview:**
  - Interactive **Crop Overlay** with outer hit margins, 4 corner L-brackets, 4 edge pill handles, draw-to-crop on full images, move-to-reposition on cropped images, and live pixel dimensions badge.
  - **Keep Aspect Ratio** toggle (locks to active paper preset or original image ratio).
  - **90°** CW/CCW rotation and **fine angle** adjustment (`-45°` to `+45°`).
  - Zero-copy **GPU Black & White** toggle using ITU-R BT.709 luminance weights (`0.2126 R, 0.7152 G, 0.0722 B`).
  - Undo/Redo history stack (up to 60 snapshots).
- **Paper Size Presets & Custom Dimensions:**
  - ISO 216 (`A1`–`A6`) and North American (`US Letter`, `US Legal`, `US Tabloid`) presets plus **Original** and **Custom** (`mm`, `cm`, `in`, `px`).
  - One-tap **Portrait / Landscape** orientation swap.
  - Configurable print **DPI** (`72`, `150`, `300`, `600`) and **Fit Mode** (`Contain`, `Cover`, `Stretch`).
  - Memory guardrail warning before extreme high-MP exports (e.g., A1 @ 300 DPI ≈ 69.7 MP).
- **Huge-Image Optimization & Fast Lossless Export:**
  - Header-only metadata reader for **JPEG (with EXIF orientation)**, **PNG**, **WebP (VP8/VP8L/VP8X)**, and **BMP**.
  - Downsampled GPU base texture (`2048 px` mobile / `4096 px` desktop) and byte-bounded `LruTileCache` (`128 MB` mobile / `512 MB` desktop) with explicit `ui.Image.dispose()`.
  - Export formats: **PNG (Lossless, `PngFilter.sub` L4)**, **WebP (Lossless)**, **BMP (Uncompressed)**, and **JPEG (80–100%, default 98%)**.
  - Drops redundant alpha channels on opaque images (and encodes 1-channel grayscale when B&W with monochrome/no grid lines) with fast byte-buffer axis-aligned line blending.
  - Idempotent EXIF orientation baking (prevents double-rotation of phone photos).
  - Live progress updates and cancellation, plus optional save to Photos/Gallery on mobile (`gal`).
  - **Web Export Offloading:** Uses a dedicated browser Web Worker (`web/export_worker.js`) with `createImageBitmap` and `OffscreenCanvas` for non-blocking PNG/JPEG export with live progress updates (with event-loop-yielding Dart fallback for BMP / WebP Lossless).
- **Favourites (Native Platforms):**
  - Mark any opened photo as a favourite with the pastel heart icon in the top toolbar.
  - Lightweight PNG thumbnails (max 320 px) are cached locally in app storage for fast browsing.
  - Browse favourites from the **Homepage** or **Open** menu with a **Grid / List view** toggle.
  - Tapping a favourite checks if it still exists on disk and prompts to keep or remove missing entries.
  - Manage favourites from **Settings → Manage Favourites** with multi-select removal (automatically cleaning up cached thumbnails).
- **Recent Files (Native Platforms):**
  - Stores up to **5** recently opened images locally via `SharedPreferences`.
  - Displayed on the homepage empty workspace for quick reopening, with missing-file prompts, long-press individual removal, and **Clear Recent Files** in Settings.

---

## Desktop Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Ctrl/Cmd + O` | Open image file |
| `Ctrl/Cmd + S` or `Shift + E` | Open Export dialog |
| `Ctrl/Cmd + Z` | Undo |
| `Ctrl/Cmd + Shift + Z` / `Ctrl + Y` | Redo |
| `G` | Toggle grid overlay |
| `B` | Toggle Black & White preview |
| `R` | Rotate 90° clockwise |
| `F` | Fit image to screen |
| `Space` (hold) | Pan cursor indicator |
| `Scroll Wheel` | Zoom anchored to cursor |
| `Esc` | Exit fullscreen studio mode |

---

## Paper Size Presets Reference

| Preset | Physical Size (mm) | 150 DPI (px) | 300 DPI (px) |
| :--- | :--- | :--- | :--- |
| **A1** | 594 × 841 | 3508 × 4967 | 7016 × 9933 |
| **A2** | 420 × 594 | 2480 × 3508 | 4961 × 7016 |
| **A3** | 297 × 420 | 1754 × 2480 | 3508 × 4961 |
| **A4** | 210 × 297 | 1240 × 1754 | 2480 × 3508 |
| **A5** | 148 × 210 | 874 × 1240 | 1748 × 2480 |
| **A6** | 105 × 148 | 620 × 874 | 1240 × 1748 |
| **US Letter** | 215.9 × 279.4 | 1275 × 1650 | 2550 × 3300 |
| **US Legal** | 215.9 × 355.6 | 1275 × 2100 | 2550 × 4200 |
| **US Tabloid** | 279.4 × 431.8 | 1650 × 2550 | 3300 × 5100 |
| **Custom** | User-defined (`mm`/`cm`/`in`/`px`) | Dynamic | Dynamic |

---

## Project Structure

```text
lib/
├── main.dart
├── app.dart                         # MaterialApp, ThemeMode, Dynamic Color
├── core/
│   ├── constants/                   # App limits, GitHub metadata, colors, paper presets
│   ├── image_engine/                # EXIF helper, header reader, LRU cache, loader, isolate exporter
│   ├── theme/                       # Material 3 Light, Dark, AMOLED Pure Black themes
│   └── utils/                       # Coordinate math, file access, desktop window, wake lock
└── features/
    ├── workspace/
    │   ├── domain/                  # Freezed models: EditState, GridConfig, PaperSizeConfig, SourceMetadata
    │   ├── application/             # Riverpod notifiers (Undo/Redo, active image bundle)
    │   └── presentation/            # Adaptive workspace, GPU canvas, GridPainter, inspector & sheets
    ├── crop_rotate/                 # Aspect-ratio lock state, interactive crop overlay & rotation controls
    ├── export/                      # Export config, isolate/worker progress notifier, export dialog
    ├── favorites/                   # FavoriteEntry, thumbnail cache helper, list/grid FavoritesScreen
    ├── recent_files/                # RecentFileEntry & persisted 5-item RecentFilesNotifier
    └── settings/                    # Persisted settings, Settings dialog & About dialog
assets/
└── fonts/                           # Local font drop-in directory (no CDN fetching)
web/
└── export_worker.js                 # Dedicated Web Worker for non-blocking PNG/JPEG export
```

---

## Getting Started

### Prerequisites

- **Flutter 3.47+** (tested with **Flutter 3.50.3 / Dart 3.14.3**)
- On **Windows**, enable **Developer Mode** (`start ms-settings:developers`) for plugin symlink support.
- On **Linux**, install GTK 3 / X11 dev packages:
  ```bash
  sudo apt-get install libgtk-3-dev libx11-dev libxi-dev clang cmake ninja-build pkg-config
  ```

### Setup & Code Generation

```bash
git clone https://github.com/vishnu-v-m/gryd.git
cd gryd
flutter pub get
dart run build_runner build
```

### Verify & Test

```bash
flutter analyze
flutter test
```

### Run & Build

```bash
# Run locally
flutter run -d windows
flutter run -d android

# Release builds
flutter build windows --release
flutter build appbundle --release
flutter build apk --release
flutter build web --release --base-href "/gryd/"
```

CI builds for Android, Windows (zip + Inno Setup `.exe`), Linux, macOS, iOS, and Web (deployed to GitHub Pages) — plus automated zero-network / zero-ads manifest checks and `{os}-gryd-{version}` release asset publishing — are configured in [.github/workflows/ci.yml](.github/workflows/ci.yml).

---

## Contributing & Reporting Bugs

Found a bug or have a feature idea? Open an issue on GitHub:

- **Issues:** [https://github.com/vishnu-v-m/gryd/issues](https://github.com/vishnu-v-m/gryd/issues)

---

## Disclaimer

This application was **built with AI**.

---

## License

Licensed under the [MIT License](LICENSE) © 2026 Vishnu Vijay.
