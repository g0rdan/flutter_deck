# Flutter Deck

Flutter Deck is an opt-in SDK for building controller-first Flutter and Flame
games for Steam Deck. It provides semantic Steam Input actions, controller-aware
Flutter UI, a Flame game-loop adapter, and Linux build tooling.

## Compatibility

| Component | Initial supported version |
| --- | --- |
| Flutter | 3.44.6 stable |
| Dart | 3.12.2 |
| Flame | 1.37.x |
| Target | Linux x64 / Steam Linux Runtime |
| Steamworks SDK | Supplied by the developer; exact supported SDK revision pending hardware validation |

The repository does not redistribute the Steamworks SDK. Obtain it through the
Steamworks partner portal and set `STEAMWORKS_SDK` to the extracted `sdk`
directory. Before publishing binaries or packages, the publisher must review
the current Steamworks SDK agreement and Valve's redistributable-library rules.
This repository does not grant redistribution rights.

## Workspace

- `packages/flutter_deck`: core runtime, Linux FFI backend, and Flutter UI
- `packages/flutter_deck_flame`: Flame update-loop integration
- `packages/flutter_deck_cli`: manifest generation, validation, and packaging
- `examples/deck_arena`: controller-driven twin-stick reference game

Run checks with:

```sh
fvm flutter pub get
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze
fvm dart run tool/check.dart
```
