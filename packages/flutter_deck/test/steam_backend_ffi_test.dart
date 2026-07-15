import 'dart:ffi';
import 'dart:io';

import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temporaryDirectory;
  late DynamicLibrary library;

  setUpAll(() async {
    temporaryDirectory = Directory.systemTemp.createTempSync(
      'flutter_deck_ffi_test.',
    );
    final output =
        '${temporaryDirectory.path}/fake_backend.${_librarySuffix()}';
    final source = [
      File('test/native/fake_backend.c'),
      File('packages/flutter_deck/test/native/fake_backend.c'),
    ].firstWhere((file) => file.existsSync()).absolute.path;
    final arguments = Platform.isMacOS
        ? ['-dynamiclib', '-o', output, source]
        : ['-shared', '-fPIC', '-o', output, source];
    final compilation = await Process.run('cc', arguments);
    expect(
      compilation.exitCode,
      0,
      reason: '${compilation.stdout}\n${compilation.stderr}',
    );
    library = DynamicLibrary.open(output);
  });

  tearDownAll(() => temporaryDirectory.deleteSync(recursive: true));

  test(
    'production bindings honor the complete native ABI contract',
    () async {
      const gameplay = DeckActionSetId('gameplay');
      const fire = DeckDigitalActionId('fire', gameplay);
      const move = DeckAnalogActionId('move', gameplay);
      const controller = DeckControllerHandle(42);
      final backend = SteamDeckBackend(library: library);
      final initialization = await backend.initialize(
        DeckActionCatalog(
          actionSets: const [gameplay],
          digitalActions: const [fire],
          analogActions: const [move],
        ),
      );

      expect(initialization.isSuccess, isTrue);
      expect(
        backend.poll().controllers.single.type,
        DeckControllerType.steamDeck,
      );
      expect(
        backend.activateActionSet(controller, gameplay),
        DeckOperationResult.completed,
      );

      final frame = backend.poll();
      expect(frame.activeActionSets[controller], gameplay);
      expect(frame.digitalValues[fire], isTrue);
      expect(frame.analogValues[move]?.x, closeTo(0.25, 0.001));
      expect(frame.analogValues[move]?.y, closeTo(-0.5, 0.001));
      expect(frame.overlayActive, isTrue);

      final glyph = await backend.glyphFor(controller, fire);
      expect(glyph.assetPath, '/tmp/steam-deck-a-button.png');
      expect(
        backend.haptic(
          controller,
          DeckHapticRequest(
            intensity: 0.75,
            duration: const Duration(milliseconds: 1),
          ),
        ),
        DeckOperationResult.completed,
      );
      expect(
        await backend.showTextEntry(
          const DeckTextEntryRequest(description: 'Pilot name'),
        ),
        isA<DeckTextEntryAccepted>().having(
          (result) => result.text,
          'text',
          'Deck Pilot',
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 2));
      await backend.shutdown();
      expect(backend.poll().controllers, isEmpty);
    },
    skip: Platform.isWindows
        ? 'The test native fake targets Unix hosts.'
        : false,
  );
}

String _librarySuffix() => Platform.isMacOS ? 'dylib' : 'so';
