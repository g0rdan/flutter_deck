library;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:decked_out/decked_out.dart';

mixin DeckedOutInput on FlameGame {
  DeckedOut get deckedOut;

  int _deckFrameToken = 0;

  DeckInputSnapshot get deckInput => deckedOut.input.snapshot;

  ValueListenable<DeckInputSnapshot> get controllerState => deckedOut.snapshots;

  bool isPressed(DeckDigitalActionId action) => deckInput.isPressed(action);

  bool justPressed(DeckDigitalActionId action) => deckInput.justPressed(action);

  bool justReleased(DeckDigitalActionId action) =>
      deckInput.justReleased(action);

  double scalar(DeckAnalogActionId action) => deckInput.analog(action).x;

  DeckAnalogValue vector(DeckAnalogActionId action) => deckInput.analog(action);

  DeckOperationResult activateActionSet(DeckActionSetId actionSet) {
    var result = DeckOperationResult.unsupported;
    for (final controller in deckInput.controllers) {
      result = deckedOut.input.activateActionSet(controller.handle, actionSet);
    }
    return result;
  }

  void enterMenuMode(DeckActionSetId menuSet) => activateActionSet(menuSet);

  void enterGameplayMode(DeckActionSetId gameplaySet) =>
      activateActionSet(gameplaySet);

  @mustCallSuper
  @override
  void update(double dt) {
    deckedOut.input.update(_deckFrameToken++);
    super.update(dt);
  }
}
