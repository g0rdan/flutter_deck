# Initial Release Status

Verified locally on macOS with Flutter 3.44.6, Dart 3.12.2, and Flame 1.37.0:

- Dart and Flutter analysis
- Core, CLI, Flame, widget, responsive-layout, and mock-backend tests
- Deterministic Dart and Steam Input VDF generation

Pending Linux and Steam Deck infrastructure:

- Compile the conditional C++ wrapper against the partner Steamworks SDK
- Build the native Linux x64 release bundle
- Run inside the selected Steam Linux Runtime
- Execute the physical Steam Deck smoke-test checklist
- Confirm Steamworks redistribution obligations before publishing binaries

Known initial limitations:

- Linux is the only production Steamworks backend.
- The ergonomic runtime selects the first connected controller for glyphs.
- Achievements, cloud configuration, matchmaking, networking, inventory,
  workshop, and DRM are outside the initial scope.
- The generator creates the action definitions; official controller layouts
  must still be authored and exported through Steam.
