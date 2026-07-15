## Context

The repository currently contains OpenSpec configuration but no implementation. The first product increment must establish both the public SDK shape and an executable proof that a Flutter/Flame Linux game can use Steamworks as a controller-first Steam Deck title.

Steam Input is action-based and requires native Steamworks initialization, callback pumping, an action manifest, controller handles, action-set activation, and per-frame input queries. Flame games consume input inside a deterministic update loop, while menus remain ordinary Flutter widgets with focus and text-entry concerns. The design must serve both execution models without coupling the core package to Flame.

The Steamworks SDK is not assumed to be publicly vendored by this repository. Full integration also depends on an App ID, the Steam client, the Steam Linux Runtime, and physical hardware; local development and continuous integration therefore require a deterministic mock backend.

## Goals / Non-Goals

**Goals:**

- Provide typed semantic actions generated from one project manifest.
- Read digital and analog Steam Input state with stable per-frame transition semantics.
- Keep the base Flutter API independent of Flame and expose a thin Flame adapter.
- Support controller-aware prompts, menu focus, text entry, haptics, and reconnection.
- Make the Steamworks boundary replaceable so unit tests and non-Steam development remain productive.
- Validate and package a native Flutter Linux release bundle for Steam delivery.
- Prove the vertical slice through a controller-driven twin-stick arena game.

**Non-Goals:**

- Running Android APKs, arbitrary Flutter bundles, or unmodified games.
- Forking Flutter or building a custom Flutter embedder.
- Providing a general-purpose game engine or replacing Flame.
- Achievements, cloud configuration, matchmaking, networking, inventory, workshop, or DRM in this change.
- Guaranteeing Steam Deck Verified status; the tooling can detect known project issues but cannot replace Valve's review.
- Supporting Windows, macOS, or mobile Steamworks backends in the first implementation.

## Decisions

### Use a small package workspace with an optional Flame adapter

The implementation will start with `packages/flutter_deck`, `packages/flutter_deck_flame`, and `packages/flutter_deck_cli`, plus `examples/deck_arena`. The base package owns models, backend selection, generated action types, controller UI primitives, and the Linux native integration. The Flame package depends on the base package and only adds game-loop coordination.

This avoids forcing Flame into ordinary Flutter applications and avoids premature fragmentation into many packages. A larger federated plugin layout can be introduced when another native platform is implemented.

### Put Steamworks behind a Dart backend contract

The public runtime will depend on a `DeckBackend` interface. Production selects `SteamDeckBackend` on supported Linux builds; tests and development can explicitly select `MockDeckBackend`. Initialization returns capabilities and a typed failure when Steam is unavailable rather than silently pretending Steam features are active.

The native Linux implementation will wrap the C++ Steamworks API behind a narrow C ABI compiled by CMake and called using `dart:ffi`. The C ABI keeps Steamworks headers and ownership rules out of Dart, permits synchronous per-frame polling, and can be exercised with a native fake. Platform channels were considered, but request/response serialization on every Flame frame adds complexity and makes snapshot timing less explicit.

### Generate Dart actions and the Steam manifest from YAML

The project-level `flutter_deck.yaml` file will be the single source for action sets, localized labels, action kind, and Steam input mode. `flutter_deck generate` will parse and validate it, then deterministically produce typed Dart identifiers and the Steam Input VDF manifest. Generated files include a source digest; validation fails when output is missing or stale.

Hand-maintained Dart strings and VDF were rejected because drift would usually be detected only on hardware. Dart annotations were also rejected for the first version because Steam metadata and localization are build inputs rather than runtime code concerns.

### Model input as immutable frame snapshots

`DeckInput.update()` will pump native callbacks and publish one immutable `DeckInputSnapshot`. A snapshot records connected controllers, the active action set, digital state, analog state, and transitions relative to the previous successful update. `justPressed` and `justReleased` remain stable for the entire frame and clear on the next update.

The Flame mixin invokes this update once at the beginning of each game update. Calling it more than once for the same frame token is idempotent. Flutter-only consumers can use a ticker or explicit polling helper, while low-frequency connection and overlay changes are also exposed through listenable state.

### Keep actions semantic and action-set scoped

Public game code consumes generated action identifiers such as `DeckActions.gameplay.move`, never physical button identifiers. Analog actions return normalized vectors or scalar values. The backend resolves controller-specific origins and glyphs. Menus and gameplay explicitly activate their corresponding action sets.

Raw physical input is excluded from the first public API. This preserves rebinding, supports different controller families, and matches Steam Input's action model.

### Make UI integration composable rather than a design system

The base package will provide a button-prompt widget, focus helpers, controller connection state, and a text-entry service. It will not impose menu visuals or navigation architecture. Prompt widgets subscribe to active-controller and action-origin changes and reserve stable layout space while glyphs load.

Text entry delegates to the Steam on-screen keyboard when available and reports completion or cancellation. A configurable Flutter dialog fallback is used by the mock backend so the same flow can be tested outside Steam.

### Treat the Steamworks SDK as an external developer prerequisite

The repository will contain the wrapper and build configuration but not assume that proprietary SDK inputs can be checked in or published. The CLI locates the SDK through documented configuration, verifies required headers and redistributable libraries, and explains missing prerequisites. The final distribution policy must be checked against the Steamworks SDK agreement before publishing packages.

### Validate a bundle without claiming certification

`flutter_deck validate` checks the action manifest, generated-source digest, App ID development configuration, Linux architecture, required native libraries, executable bit, bundle layout, and reference resolution configuration. `flutter_deck package` copies a release bundle and required redistributables into a deterministic staging directory without modifying the source build.

The validator reports errors for conditions that prevent execution and warnings for Deck experience recommendations. It does not label a title Verified or Playable.

## Risks / Trade-offs

- [Steamworks SDK access and redistribution terms limit fully automated setup] -> Keep SDK artifacts external, document configuration, and complete a licensing review before publication.
- [Flutter Linux engine or Steamworks updates can break the native wrapper] -> Keep the C ABI narrow, pin tested compatibility ranges, and test the wrapper independently.
- [Steam behavior cannot be reproduced completely in CI] -> Use contract tests against a mock/native fake and maintain a physical Deck smoke-test checklist for releases.
- [Polling callbacks from the wrong thread or more than once per frame can create inconsistent state] -> Centralize callback pumping in the backend and enforce frame-token idempotency.
- [Generated files create workflow friction] -> Make generation deterministic, provide precise stale-output diagnostics, and run the check in tests.
- [A single-controller reference game can hide multiplayer assumptions] -> Model controller handles as a collection now, while limiting the sample and first ergonomic API to one active player.
- [Packaging against host libraries can fail inside the Steam Linux Runtime] -> Inspect dynamic dependencies and add an explicit runtime smoke test before release.
- [Controller glyph files may be unavailable or change when the active origin changes] -> Cache by controller/action/origin, invalidate on origin changes, and provide a stable generic fallback.

## Migration Plan

This is a greenfield change with no user migration. Implementation will land in vertical increments: workspace and contracts, mock backend and generator, native Steam Input wrapper, Flame adapter and UI, then build tooling and the reference game. Any incomplete native integration remains opt-in behind backend selection until the Deck smoke test passes.

Rollback consists of removing the new packages and example; no existing runtime behavior or persisted data is changed.

## Open Questions

- Which Steamworks SDK versions and Flutter stable versions will define the initial supported compatibility matrix?
- Can the required Steamworks redistributable be included in published package fixtures, or must every developer provide it locally?
- Should `flutter_deck package` emit SteamPipe build scripts in the first release or only a depot-ready directory?
- Which controller should become active when several controllers provide input simultaneously?

