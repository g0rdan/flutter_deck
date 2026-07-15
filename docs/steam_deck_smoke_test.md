# Steam Deck Smoke Test

Run this checklist on a retail Steam Deck before publishing a release.

## Launch And Runtime

- [ ] Deploy the staged Linux x64 bundle through the SteamOS Devkit Client.
- [ ] Launch it from Game Mode without a launcher, terminal, or desktop dialog.
- [ ] Confirm Steam API and Steam Input initialize without fallback.
- [ ] Confirm the Steam overlay opens and closes without corrupting focus.
- [ ] Suspend and resume the Deck during both menu and gameplay states.

## Input

- [ ] Navigate every menu using Deck controls only.
- [ ] Confirm menu and gameplay action sets switch on pause and resume.
- [ ] Verify left-stick movement and right-stick or trackpad aiming.
- [ ] Verify firing, dash haptics, and pause actions.
- [ ] Connect a second controller family and verify prompts change.
- [ ] Disconnect and reconnect the active controller during gameplay.
- [ ] Enter and cancel a player name with the Steam on-screen keyboard.

## Display And Performance

- [ ] Check fullscreen rendering at 1280x800 and 1280x720.
- [ ] Dock to an external display and return to handheld mode.
- [ ] Verify prompts, menus, and text remain legible and unclipped.
- [ ] Record frame pacing and confirm the default setup sustains its target.

## Packaging

- [ ] Verify `libflutter_deck_plugin.so` and `libsteam_api.so` are in `lib/`.
- [ ] Verify the selected Steam Linux Runtime has no missing dependencies.
- [ ] Remove `steam_appid.txt` from the shipping depot.
- [ ] Complete Valve's Steam Deck compatibility review separately; this SDK's
      validation output is not a compatibility rating.

