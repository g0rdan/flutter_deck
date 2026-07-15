# flutter_deck_flame

Flame adapter for `flutter_deck`. Mix `FlutterDeckInput` into a `FlameGame` to
poll one immutable Steam Input snapshot before components update each frame.

```dart
class Game extends FlameGame with FlutterDeckInput {
  @override
  final FlutterDeck flutterDeck;

  Game(this.flutterDeck);

  @override
  void update(double dt) {
    super.update(dt);
    final move = vector(DeckActions.gameplay.move);
  }
}
```

