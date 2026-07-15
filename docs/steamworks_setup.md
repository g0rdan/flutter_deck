# Steamworks Setup

## Prerequisites

Use Flutter 3.44.6 stable, Dart 3.12.2, a Linux x64 build host, CMake, GTK 3
development files, the Steam Linux client, and a Steamworks App ID.

Download the Steamworks SDK through the Steamworks partner portal. Do not copy
the SDK headers or complete SDK into this repository. Point the build to the
SDK directory:

```sh
export STEAMWORKS_SDK="$HOME/steamworks_sdk/sdk"
```

The build expects:

```text
$STEAMWORKS_SDK/public/steam/steam_api.h
$STEAMWORKS_SDK/redistributable_bin/linux64/libsteam_api.so
```

`libsteam_api.so` is copied into the final game bundle when the SDK is
configured. Publishing teams are responsible for complying with the current
Steamworks SDK agreement. The Dart and Flutter packages do not redistribute
Valve's SDK, headers, or binary.

## Development App ID

Place the numeric development App ID in `steam_appid.txt` beside the executable
while launching outside Steam. Do not ship this file in a Steam depot.

The generated `steam_input/actions.vdf` is the source IGA definition. During
development, name it `game_actions_<appid>.vdf` and install it in Steam's Linux
`controller_config` directory, or configure the corresponding bundled action
manifest and official controller configurations through Steamworks.

## Build

```sh
fvm flutter pub get
cd examples/deck_arena
fvm dart run flutter_deck_cli:flutter_deck generate
fvm flutter build linux --release
fvm dart run flutter_deck_cli:flutter_deck package \
  --bundle build/linux/x64/release/bundle \
  --output ../../dist/deck_arena
```

The reference game defaults to the mock backend. Build or run it with
`--dart-define=FLUTTER_DECK_USE_STEAM=true` for Steamworks integration.

