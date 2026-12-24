# Drub — Tibetan Buddhist Practice Tracker

**སྒྲུབ།** (*drub*) is a mobile app for tracking the accumulation of Tibetan Buddhist practices — mantras, prostrations, mandala offerings, and other ngöndro or long-term commitments.

## Overview

Practitioners in the Tibetan Buddhist tradition often commit to accumulating large numbers of recitations or practices over months or years. Drub provides a focused, contemplative interface for recording and visualizing that progress — without distractions.

## Features

- **Practice tracking** — create practices with a target count, daily goal, and mala size
- **Mala-based accumulation** — tap to add one mala at a time; edit manually when needed
- **Progress visualization** — progress bar, total accumulated, and remaining count per practice
- **Daily calendar** — visual overview of practice days across the month
- **Rotating lama quotes** — verified teachings from Dudjom Rinpoche, Dilgo Khyentse Rinpoche, Patrul Rinpoche, and Nyoshul Khen Rinpoche (sourced from [Lotsawa House](https://lotsawahouse.org))
- **Four languages** — English, Portuguese, Spanish and French; follows the phone language and can be changed in Settings
- **Offline-first** — all data stored locally on device
- **Backup** — export and import a file, or connect a Google account for an automatic daily backup

## Design

Inspired by the aesthetic of contemplative Tibetan Buddhist institutions — deep maroon, gold, and cream tones; Cormorant Garamond serif typography for titles; Raleway for labels and actions. Designed for daily use.

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter |
| State management | Riverpod (with code generation) |
| Database | Isar (local NoSQL) |
| Navigation | GoRouter |
| Fonts | Cormorant Garamond, Raleway (Google Fonts) |

## Getting Started

```bash
flutter pub get
dart run build_runner build
flutter run
```

Requires Flutter 3.x and Dart 3.x.

## Texts and languages

Texts live in `lib/core/l10n/arb`, one file per language, with `app_en.arb` as the template. After changing them:

```bash
flutter gen-l10n
```

## Google Drive backup

The option stays hidden until the client IDs below are filled in. The app only asks for the `drive.appdata` scope, which gives access to its own hidden folder and to no other file.

1. In the [Google Cloud console](https://console.cloud.google.com), create a project and enable the **Google Drive API**.
2. Configure the OAuth consent screen and add the `drive.appdata` scope.
3. Create an OAuth client of type **Android** with the package `com.drub.drub` and the SHA-1 of each signing key: debug, release and, when published, the one from Play App Signing.
4. Create an OAuth client of type **Web application** and copy its ID to `serverClientId` in `lib/features/backup/data/google/google_backup_config.dart`.
5. For iOS, create an OAuth client of type **iOS**, copy its ID to `iosClientId` in the same file and add the reversed ID as a URL scheme in `ios/Runner/Info.plist`.

To read the SHA-1 of a key:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android
```

## Release signing

Create a key once and keep a copy of it somewhere safe. Losing it can stop you from updating the published app.

```bash
keytool -genkeypair -v -keystore ~/drub-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias drub
```

Then create `android/key.properties` (ignored by git):

```properties
storeFile=/absolute/path/to/drub-release.jks
storePassword=...
keyAlias=drub
keyPassword=...
```

Without this file, release builds fall back to the debug key and cannot be published.

## Lama Quotes Sources

All quotes are verified translations from [Lotsawa House](https://lotsawahouse.org):

- Dudjom Rinpoche — *Calling the Guru from Afar*
- Dilgo Khyentse Rinpoche — *Heart Advice in Four Lines*, *Advice to Three-Year Retreatants*, *Advice to Jamyang Gyaltsen*
- Patrul Rinpoche — *Preliminary Points*
- Nyoshul Khen Rinpoche — *Natural Great Peace*, *Mindfulness: The Mirror of the Mind*

## License

MIT
