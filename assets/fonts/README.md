# Bundled Local Fonts

Per the project's **Zero Network Dependency** rule, fonts must never be fetched from CDNs (e.g., `google_fonts`).

Place any open-source SIL OFL font files (such as `Inter` or `Roboto`) in this directory and register them under `flutter.fonts` in `pubspec.yaml`. By default, the app uses each platform's built-in system Material 3 typography with zero network access.
