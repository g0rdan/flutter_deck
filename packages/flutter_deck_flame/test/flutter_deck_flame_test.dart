import 'package:flame/game.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_deck_flame/flutter_deck_flame.dart';
import 'package:flutter_test/flutter_test.dart';

const controller = DeckController(
  handle: DeckControllerHandle(1),
  type: DeckControllerType.steamDeck,
);
const gameplay = DeckActionSetId('gameplay');
const fire = DeckDigitalActionId('fire', gameplay);

final class TestGame extends FlameGame with FlutterDeckInput {
  TestGame(this.flutterDeck);

  @override
  final FlutterDeck flutterDeck;
}

void main() {
  test('polls once and preserves transitions for each Flame frame', () async {
    final backend = MockDeckBackend(controllers: [controller]);
    final runtime = await FlutterDeck.initialize(backend: backend);
    final game = TestGame(runtime);

    game.update(1 / 60);
    backend.setDigital(fire, pressed: true);
    game.update(1 / 60);
    expect(game.justPressed(fire), isTrue);
    game.update(1 / 60);
    expect(game.justPressed(fire), isFalse);
    expect(game.isPressed(fire), isTrue);
    expect(backend.pollCount, 3);
  });

  test('switches action sets without recreating the game', () async {
    final backend = MockDeckBackend(controllers: [controller]);
    final runtime = await FlutterDeck.initialize(backend: backend);
    final game = TestGame(runtime)..update(1 / 60);

    expect(game.activateActionSet(gameplay), DeckOperationResult.completed);
    game.update(1 / 60);
    expect(game.deckInput.activeActionSets[controller.handle], gameplay);
  });
}
