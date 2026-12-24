<div align="center">

<img src="docs/images/icon.svg" alt="Drub icon, three mala beads with the middle one in gold" width="128" />

# Drub

**Every mala counts. Drub keeps the total.**

A quiet companion for Tibetan Buddhist practice. It counts mantras,
prostrations, mandala offerings and any other accumulation, for as long as the
commitment lasts.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-7B2230?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12-7B2230?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2-B8862F?style=flat-square)](https://riverpod.dev)
[![Isar](https://img.shields.io/badge/Isar-3-B8862F?style=flat-square)](https://isar.dev)

[Features](#features) · [Install](#install) · [Privacy](#privacy) · [Architecture](#architecture) · [Development](#development)

<br />

<img src="docs/images/screenshots.webp" alt="Drub's welcome screen, practice list and counting screen" width="760" />

</div>

## Why

སྒྲུབ། (*drub*) means to practice, to accomplish. A commitment of a hundred
thousand repetitions takes months or years, and the number should not take up
room in the mind. Drub holds the count, so you can go back to the practice.

## Features

- 📿 **One tap, one mala.** The whole lower half of the screen is the button, so you can count without looking. A tap too many can be undone.
- 🎯 **A target and a pace.** Pick a daily goal and see when you finish, or pick the date and see how much to do each day.
- 🪷 **Made for ngöndro.** Group your practices, put them in order and give each one its own image and mala size.
- 📈 **Where you are.** Total done, what remains and the last day you practiced.
- 📦 **Backup you control.** Export everything to a file and restore it on another phone.
- 💬 **Four languages.** English, Portuguese, Spanish and French, following your phone.

## Install

> [!NOTE]
> Drub is not in the app stores yet, so it is installed from source.

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44+ and a
connected phone.

```sh
git clone https://github.com/boloto1979/drub-app.git
cd drub-app
flutter pub get
dart run build_runner build
flutter run
```

## Privacy

No account, ads or telemetry. Your practices stay in a database on your phone,
and the app works without internet. The full text is in [PRIVACY.md](PRIVACY.md).

## Architecture

Each feature keeps its own data, state and screens. The screens watch the
database, so saving a mala updates everything that shows it.

| Path | What is inside |
|---|---|
| `lib/features/practice` | Practices, groups, counting and history |
| `lib/features/backup` | Export, import and the backup format |
| `lib/features/welcome` | First screen |
| `lib/features/settings` | Language, counting, groups and backup options |
| `lib/features/privacy` | Privacy text and contact |
| `lib/core` | Theme, routes and texts |
| `lib/shared` | Database, preferences and common widgets |

## Development

| Command | What it does |
|---|---|
| `flutter run` | Builds and opens the app |
| `flutter test` | All tests |
| `flutter analyze` | Static checks |
| `flutter gen-l10n` | Updates the texts after a change |
| `dart run build_runner build` | Updates the generated code after changing a model or provider |

**Adding a language:** create an `app_xx.arb` in `lib/core/l10n/arb` and add its
code to `CFBundleLocalizations` in `ios/Runner/Info.plist`. A test checks that
every language has every text.

## Credits

[Cormorant Garamond](https://github.com/CatharsisFonts/Cormorant) ·
[Poppins](https://github.com/itfoundry/Poppins)

<sub>[MIT license](LICENSE).</sub>
