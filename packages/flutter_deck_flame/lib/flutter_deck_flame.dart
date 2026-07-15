library;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_deck/flutter_deck.dart';

mixin FlutterDeckInput on FlameGame {
  FlutterDeck get flutterDeck;

  int _deckFrameToken = 0;

  DeckInputSnapshot get deckInput => flutterDeck.input.snapshot;

  ValueListenable<DeckInputSnapshot> get controllerState =>
      flutterDeck.snapshots;

  bool isPressed(DeckDigitalActionId action) => deckInput.isPressed(action);

  bool justPressed(DeckDigitalActionId action) => deckInput.justPressed(action);

  bool justReleased(DeckDigitalActionId action) =>
      deckInput.justReleased(action);

  double scalar(DeckAnalogActionId action) => deckInput.analog(action).x;

  DeckAnalogValue vector(DeckAnalogActionId action) => deckInput.analog(action);

  DeckOperationResult activateActionSet(DeckActionSetId actionSet) {
    var result = DeckOperationResult.unsupported;
    for (final controller in deckInput.controllers) {
      result = flutterDeck.input.activateActionSet(
        controller.handle,
        actionSet,
      );
    }
    return result;
  }

  void enterMenuMode(DeckActionSetId menuSet) => activateActionSet(menuSet);

  void enterGameplayMode(DeckActionSetId gameplaySet) =>
      activateActionSet(gameplaySet);

  @mustCallSuper
  @override
  void update(double dt) {
    flutterDeck.input.update(_deckFrameToken++);
    super.update(dt);
  }
}
