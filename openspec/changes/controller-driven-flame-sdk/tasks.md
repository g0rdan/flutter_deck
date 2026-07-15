## 1. Workspace And Prerequisites

- [x] 1.1 Create the Dart/Flutter workspace with `flutter_deck`, `flutter_deck_flame`, and `flutter_deck_cli` packages plus the `deck_arena` example
- [x] 1.2 Configure shared analysis, formatting, test commands, and continuous integration for all workspace packages
- [x] 1.3 Document the supported Flutter, Flame, Linux toolchain, and Steamworks SDK compatibility matrix for the initial release
- [ ] 1.4 Document external Steamworks SDK setup and resolve redistributable licensing requirements before publishing artifacts

## 2. Action Manifest And Generation

- [x] 2.1 Define typed models for action sets, digital actions, analog actions, localization labels, and supported Steam input modes
- [x] 2.2 Implement YAML parsing with source-located diagnostics for duplicate, missing, and invalid manifest values
- [x] 2.3 Implement deterministic typed Dart action generation with a source digest
- [x] 2.4 Implement deterministic Steam Input VDF generation from the same manifest model
- [x] 2.5 Add `flutter_deck generate` and stale-output detection to the CLI
- [x] 2.6 Add parser, validation, determinism, and stale-output tests with valid and invalid manifest fixtures

## 3. Core Runtime And Mock Backend

- [x] 3.1 Define public identifiers, controller handles and types, capability results, initialization failures, glyphs, haptic requests, and text-entry results
- [x] 3.2 Define the replaceable `DeckBackend` contract and explicit backend selection and initialization flow
- [x] 3.3 Implement immutable input snapshots with normalized analog values and one-frame digital transition semantics
- [x] 3.4 Implement frame-token idempotency and active action-set state in the input coordinator
- [x] 3.5 Implement the configurable mock backend for controllers, input values, glyphs, haptics, and text entry
- [x] 3.6 Add backend contract and snapshot tests covering initialization failures, transitions, action-set changes, reconnects, and multiple updates per frame

## 4. Linux Steamworks Backend

- [x] 4.1 Create the Linux CMake integration and narrow C ABI wrapper without vendoring externally supplied Steamworks SDK files
- [x] 4.2 Implement native Steam API and Steam Input initialization, shutdown, callback pumping, and typed failure reporting
- [x] 4.3 Implement controller enumeration, controller-type reporting, action handle resolution, and action-set activation
- [x] 4.4 Implement native digital and analog action polling with normalized C ABI result structures
- [x] 4.5 Implement action-origin glyph resolution, cache invalidation inputs, and generic fallback behavior
- [x] 4.6 Implement bounded haptic requests and unsupported-capability results
- [x] 4.7 Implement Steam on-screen keyboard requests and accepted or cancelled completion callbacks
- [x] 4.8 Implement Dart FFI bindings and the production `SteamDeckBackend` over the C ABI
- [x] 4.9 Add native fake and Dart integration tests for the C ABI ownership, callback, input, glyph, haptic, and text-entry contracts

## 5. Flame Integration

- [x] 5.1 Implement the Flame mixin that advances input exactly once before components update each frame
- [x] 5.2 Expose polling helpers for pressed, just-pressed, just-released, scalar, and vector semantic actions
- [x] 5.3 Implement lifecycle-driven menu and gameplay action-set switching for pause and resume flows
- [x] 5.4 Surface controller disconnect and reconnect state without recreating the Flame game
- [x] 5.5 Add Flame tests using explicit mock states to verify frame ordering, transitions, action-set restoration, and reconnection

## 6. Controller-Native Flutter UI

- [x] 6.1 Implement a stable-size semantic action prompt that reacts to controller-origin and glyph changes
- [x] 6.2 Implement directional focus, confirm, cancel, and dialog focus-restoration helpers using semantic actions
- [x] 6.3 Implement reusable controller-disconnected state and blocking reconnect presentation
- [x] 6.4 Implement the unified Steam text-entry service and configurable Flutter fallback for the mock backend
- [x] 6.5 Add widget tests for prompt updates, asynchronous glyph fallback, controller-only focus traversal, reconnection, and text-entry completion

## 7. Validation And Packaging

- [x] 7.1 Implement project validation for manifest correctness, generated digests, App ID development configuration, SDK paths, and Linux configuration
- [x] 7.2 Implement Linux release-bundle inspection for layout, architecture, permissions, native libraries, action manifest, and dynamic dependencies
- [x] 7.3 Classify blocking errors separately from Deck-experience warnings without producing compatibility-rating claims
- [x] 7.4 Implement deterministic depot-ready staging that preserves the original Flutter build output
- [x] 7.5 Add CLI integration tests for valid projects, missing prerequisites, incomplete bundles, warning-only conditions, and repeatable staging

## 8. Twin-Stick Reference Game

- [x] 8.1 Define and generate menu and gameplay actions for movement, aiming, firing, pause, confirm, cancel, and text entry
- [x] 8.2 Build controller-only main, pause, settings, reconnect, and player-name UI flows
- [x] 8.3 Build the Flame arena loop with twin-stick movement and aiming, firing, and haptic feedback
- [x] 8.4 Integrate action-set switching, dynamic prompts, overlay-safe pause behavior, and controller reconnection
- [x] 8.5 Add mock-backend integration tests that complete the menu-to-gameplay-to-pause flow without Steam
- [x] 8.6 Add responsive tests for unclipped interactive content at 1280x800 and 1280x720 and configure fullscreen Linux launch

## 9. End-To-End Verification

- [ ] 9.1 Build and validate the example as a native Flutter Linux release bundle
- [ ] 9.2 Package the example into the depot-ready staging layout and smoke test it through the configured Steam Linux Runtime
- [ ] 9.3 Document and execute the physical Steam Deck checklist for launch, both analog actions, action sets, glyph changes, haptics, keyboard, reconnect, and display modes
- [x] 9.4 Record verified toolchain versions, remaining limitations, and release-readiness results in the project documentation
