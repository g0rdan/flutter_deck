import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const controller = DeckController(
    handle: DeckControllerHandle(1),
    type: DeckControllerType.steamDeck,
  );
  const gameplay = DeckActionSetId('gameplay');
  const fire = DeckDigitalActionId('fire', gameplay);
  const move = DeckAnalogActionId('move', gameplay);

  test('mock backend initializes without Steam', () async {
    final runtime = await FlutterDeck.initialize(
      backend: MockDeckBackend(controllers: [controller]),
    );
    expect(runtime.capabilities, contains(DeckCapability.steamInput));
    await runtime.dispose();
  });

  test('input transitions remain stable for one frame token', () {
    final backend = MockDeckBackend(controllers: [controller]);
    final input = DeckInputCoordinator(backend);
    input.update(1);
    backend.setDigital(fire, pressed: true);
    final pressed = input.update(2);
    final repeated = input.update(2);

    expect(pressed.justPressed(fire), isTrue);
    expect(repeated.justPressed(fire), isTrue);
    expect(backend.pollCount, 2);
    expect(input.update(3).justPressed(fire), isFalse);
  });

  test('analog values clamp and action sets follow controllers', () {
    final backend = MockDeckBackend(controllers: [controller]);
    final input = DeckInputCoordinator(backend);
    backend.setAnalog(move, const DeckAnalogValue(2, -3));

    expect(
      input.activateActionSet(controller.handle, gameplay),
      DeckOperationResult.completed,
    );
    final snapshot = input.update(1);
    expect(snapshot.analog(move).x, 1);
    expect(snapshot.analog(move).y, -1);
    expect(snapshot.activeActionSets[controller.handle], gameplay);
  });

  test('controller reconnect does not recreate input', () {
    final backend = MockDeckBackend(controllers: [controller]);
    final input = DeckInputCoordinator(backend);
    expect(input.update(1).controllers, hasLength(1));
    backend.disconnect(controller.handle);
    expect(input.update(2).controllers, isEmpty);
    backend.connect(controller);
    expect(input.update(3).controllers, hasLength(1));
  });
}
