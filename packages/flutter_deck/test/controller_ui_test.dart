import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

const controller = DeckController(
  handle: DeckControllerHandle(7),
  type: DeckControllerType.steamDeck,
);
const menu = DeckActionSetId('menu');
const confirm = DeckDigitalActionId('confirm', menu);
const down = DeckDigitalActionId('down', menu);
const up = DeckDigitalActionId('up', menu);
const left = DeckDigitalActionId('left', menu);
const right = DeckDigitalActionId('right', menu);
const cancel = DeckDigitalActionId('cancel', menu);

void main() {
  testWidgets('action prompt reserves size and resolves a glyph', (
    tester,
  ) async {
    final backend = MockDeckBackend(
      controllers: [controller],
      glyphHandler: (controller, action) async => const DeckGlyph(label: 'A'),
    );
    final runtime = await FlutterDeck.initialize(backend: backend);
    runtime.input.update(0);
    addTearDown(runtime.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: DeckActionPrompt(
          runtime: runtime,
          action: confirm,
          label: 'Select',
        ),
      ),
    );
    final initialSize = tester.getSize(find.byType(SizedBox).first);
    await tester.pump();

    expect(find.text('A'), findsOneWidget);
    expect(tester.getSize(find.byType(SizedBox).first), initialSize);
  });

  testWidgets('reconnect view blocks and restores its child', (tester) async {
    final backend = MockDeckBackend();
    final runtime = await FlutterDeck.initialize(backend: backend);
    runtime.input.update(0);
    addTearDown(runtime.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: DeckControllerReconnect(
          runtime: runtime,
          child: const Text('Game'),
        ),
      ),
    );
    expect(find.text('Controller disconnected'), findsOneWidget);
    expect(find.text('Game'), findsNothing);

    backend.connect(controller);
    runtime.input.update(1);
    await tester.pump();
    expect(find.text('Game'), findsOneWidget);
  });

  testWidgets('directional input moves focus and dialogs restore it', (
    tester,
  ) async {
    final backend = MockDeckBackend(controllers: [controller]);
    final runtime = await FlutterDeck.initialize(backend: backend);
    runtime.input.update(0);
    addTearDown(runtime.dispose);
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => DeckControllerFocusScope(
            runtime: runtime,
            up: up,
            down: down,
            left: left,
            right: right,
            confirm: confirm,
            cancel: cancel,
            child: Column(
              children: [
                FilledButton(
                  focusNode: first,
                  autofocus: true,
                  onPressed: () => showDeckDialog<void>(
                    context: context,
                    builder: (context) =>
                        const AlertDialog(content: Text('Dialog')),
                  ),
                  child: const Text('First'),
                ),
                FilledButton(
                  focusNode: second,
                  onPressed: () {},
                  child: const Text('Second'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(first.hasFocus, isTrue);

    backend.setDigital(down, pressed: true);
    runtime.input.update(1);
    await tester.pump();
    expect(second.hasFocus, isTrue);

    first.requestFocus();
    await tester.pump();
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsOneWidget);
    Navigator.of(tester.element(find.text('Dialog'))).pop();
    await tester.pumpAndSettle();
    expect(first.hasFocus, isTrue);
  });

  test('mock text entry supports accepted and cancelled results', () async {
    final accepted = MockDeckBackend(
      textEntryHandler: (request) async =>
          DeckTextEntryAccepted('${request.initialText} accepted'),
    );
    final runtime = await FlutterDeck.initialize(backend: accepted);
    final result = await runtime.showTextEntry(
      const DeckTextEntryRequest(description: 'Name', initialText: 'Deck'),
    );
    expect(result, isA<DeckTextEntryAccepted>());
    await runtime.dispose();

    final cancelled = await MockDeckBackend().showTextEntry(
      const DeckTextEntryRequest(description: 'Name'),
    );
    expect(cancelled, isA<DeckTextEntryCancelled>());
  });

  test('unsupported haptics are reported without failure', () {
    final backend = MockDeckBackend(
      controllers: [controller],
      supportsHaptics: false,
    );
    expect(
      backend.haptic(
        controller.handle,
        DeckHapticRequest(
          intensity: 1,
          duration: const Duration(milliseconds: 50),
        ),
      ),
      DeckOperationResult.unsupported,
    );
  });
}
