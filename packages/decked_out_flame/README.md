# decked_out_flame

Flame adapter for `decked_out`. Mix `DeckedOutInput` into a `FlameGame` to
poll one immutable Steam Input snapshot before components update each frame.

```dart
class Game extends FlameGame with DeckedOutInput {
  @override
  final DeckedOut deckedOut;

  Game(this.deckedOut);

  @override
  void update(double dt) {
    super.update(dt);
    final move = vector(DeckActions.gameplay.move);
  }
}
```

