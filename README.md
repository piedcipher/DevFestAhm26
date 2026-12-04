# DevFest Ahmedabad 2026

An unofficial Flutter app made for convenient offline access to DevFest
Ahmedabad 2026 sessions and speakers. Data is bundled from
https://devfest26.gdgahmedabad.com/ and may change; check the official site for
the latest details.

## Features

- **Schedule**: chronological agenda with session times, speakers, tracks,
  and rooms.
- **Speakers**: searchable directory with bio, company, location, and linked
  session(s) for every speaker.
- Search and track filtering (Mobile, Web / Cloud, Non-Tech / Startup,
  Workshop, or keynotes and breaks) shared across both sections.
- Room filtering in the schedule, combined with search and track filters.
- Location filtering in the speaker directory, combined with search and track filters.
- Speaker cards and details highlight listed Google Developer Experts.
- Bottom navigation to switch between Schedule and Speakers.
- Minimal layout with a title and pinned theme control above the search fields.
- The data-source link opens the official website in a browser.
- Light and dark glass-inspired themes with soft depth, a high-contrast fallback,
  and a saved System/Light/Dark cycle button.
- Floating header and bottom navigation use
  [`liquid_glass_renderer`](https://pub.dev/packages/liquid_glass_renderer)
  (prerelease). Full refraction needs Impeller with Flutter GPU, enabled on
  Android in `AndroidManifest.xml`; elsewhere it falls back to frosted glass.

## Project structure

```text
lib/
  app/
    domain/track.dart            Shared track taxonomy used by both sections
    app_theme.dart               Light/dark ThemeData + shared AppColors tokens
    root_shell.dart              Bottom navigation shell
    devfest_app.dart             MaterialApp + theme
  features/schedule/
    data/                       Bundled agenda
    domain/                     Schedule event model
    presentation/               Schedule screen and event card
  features/speakers/
    data/                       Bundled speaker directory and photo paths
    domain/                     Speaker and session model
    presentation/               Speakers screen, speaker card, and detail sheet
  main.dart                     App entry point
test/
  widget_test.dart              Navigation, schedule, and speaker tests
                                 (search, filter, detail sheet, accessibility)
```

Speaker photos are bundled under `assets/speakers/`.

## Run and validate

```sh
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk
```

## Web (WASM) and GitHub Pages

```sh
flutter build web --wasm
dart run peanut --wasm --extra-args "--base-href=/DevFestAhm26/"
```

The first command builds into `build/web`. [`peanut`](https://pub.dev/packages/peanut)
builds the same bundle and commits it to the local `gh-pages` branch; push that
branch to publish it. Add `--dry-run` to check the setup without committing.

The agenda and speaker directory are based on the DevFest Ahmedabad 2026
[schedule](https://devfest26.gdgahmedabad.com/schedule) and
[speakers](https://devfest26.gdgahmedabad.com/speakers) pages. Speaker photos
are bundled with the app, with initials used when a photo is unavailable.
