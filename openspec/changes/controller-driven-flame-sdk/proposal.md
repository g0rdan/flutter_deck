## Why

Flutter and Flame can produce native Linux games, but developers currently lack a cohesive SDK for making those games behave like native Steam Deck titles. This change establishes the smallest end-to-end developer experience for semantic Steam Input, controller-driven Flame gameplay, Deck-appropriate UI, and a validated Steam-ready Linux build.

## What Changes

- Introduce a typed, semantic action model with action sets, digital actions, analog actions, controller discovery, glyph lookup, and haptic feedback.
- Add a Linux Steamworks backend plus a mock backend so games can run and be tested without an active Steam client.
- Add Flame integration that polls stable input snapshots during the game loop and coordinates action sets with game lifecycle state.
- Add controller-oriented Flutter UI primitives for button prompts, focus navigation, controller reconnection, and Steam on-screen keyboard requests.
- Add a manifest-driven generator that produces typed Dart action identifiers and a Steam Input action manifest from one project definition.
- Add validation and packaging commands for a native Flutter Linux bundle intended for the Steam Linux Runtime.
- Add a twin-stick Flame arena reference game that demonstrates the complete controller-first flow at Steam Deck resolutions.
- Exclude achievements, cloud-save configuration, matchmaking, networking, inventory, workshop support, DRM, arbitrary APK execution, and a custom Flutter embedder from this initial change.

## Capabilities

### New Capabilities

- `steam-input-actions`: Define, generate, initialize, and consume semantic Steam Input actions through Steamworks and mock backends.
- `flame-controller-integration`: Poll controller input in the Flame update loop and coordinate action sets with game lifecycle transitions.
- `controller-native-ui`: Present controller-aware prompts, focus behavior, text entry, and connection state in Flutter UI.
- `deck-build-tooling`: Validate, package, and demonstrate a Flutter Linux game suitable for controller-first use on Steam Deck.

### Modified Capabilities

None.

## Impact

- Creates the initial Dart/Flutter package structure, a Linux C/C++ plugin boundary, a Flame adapter package, CLI tooling, and an example game.
- Introduces dependencies on Flutter Linux desktop support, Flame, Dart FFI or Flutter's Linux plugin interface, the Steamworks SDK, CMake, and Steam Input manifest formats.
- Requires access to a Steamworks App ID and physical Steam Deck testing for full integration verification; automated tests use the mock backend.
- Establishes public APIs and generated artifacts that will require compatibility discipline in subsequent releases.
