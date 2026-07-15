import 'package:deck_arena/generated/deck_actions.dart';
import 'package:deck_arena/main.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

const controller = DeckController(
  handle: DeckControllerHandle(1),
  type: DeckControllerType.steamDeck,
);

void main() {
  Future<(FlutterDeck, MockDeckBackend)> createRuntime() async {
    final backend = MockDeckBackend(controllers: [controller]);
    final runtime = await FlutterDeck.initialize(
      backend: backend,
      catalog: DeckActions.catalog,
    );
    runtime.input.update(0);
    runtime.input.activateActionSet(controller.handle, DeckActions.menu.set);
    return (runtime, backend);
  }

  for (final size in const [Size(1280, 800), Size(1280, 720)]) {
    testWidgets('menu fits ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final (runtime, _) = await createRuntime();
      addTearDown(runtime.dispose);

      await tester.pumpWidget(DeckArenaApp(runtime: runtime));
      await tester.pump();

      expect(find.text('DECK ARENA'), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mock controller completes gameplay and pause flow', (
    tester,
  ) async {
    final (runtime, backend) = await createRuntime();
    addTearDown(runtime.dispose);
    await tester.pumpWidget(DeckArenaApp(runtime: runtime));
    await tester.pump();

    backend.setDigital(DeckActions.menu.confirm, pressed: true);
    await tester.pump(const Duration(milliseconds: 17));
    await tester.pump();

    expect(
      find.byWidgetPredicate((widget) => widget is GameWidget),
      findsOneWidget,
    );

    backend.setDigital(DeckActions.menu.confirm, pressed: false);
    backend.setDigital(DeckActions.gameplay.pause, pressed: true);
    await tester.pump(const Duration(milliseconds: 17));
    await tester.pump();
    expect(find.text('PAUSED'), findsOneWidget);

    backend.setDigital(DeckActions.gameplay.pause, pressed: false);
    backend.setDigital(DeckActions.menu.confirm, pressed: false);
    await tester.pump(const Duration(milliseconds: 17));
    backend.setDigital(DeckActions.menu.confirm, pressed: true);
    await tester.pump(const Duration(milliseconds: 17));
    await tester.pump();
    expect(find.text('PAUSED'), findsNothing);
  });
}
