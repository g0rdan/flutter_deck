# flutter_deck

Semantic Steam Input and controller-native Flutter UI for Linux games.

```dart
final runtime = await FlutterDeck.initialize(
  catalog: DeckActions.catalog,
);

final snapshot = runtime.input.update(frameNumber);
if (snapshot.justPressed(DeckActions.gameplay.fire)) {
  fire();
}
```

Steamworks is optional at build time. Without `STEAMWORKS_SDK`, the Linux
library builds a stub that reports a typed initialization failure. Tests and
local UI development can use `MockDeckBackend`.

See the repository documentation for SDK setup and Steam Deck verification.

