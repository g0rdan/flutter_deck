import 'package:flutter/foundation.dart';

import 'backend.dart';
import 'input.dart';
import 'models.dart';
import 'steam_backend.dart';

final class FlutterDeck {
  FlutterDeck._(this.backend, this.capabilities)
    : input = DeckInputCoordinator(backend);

  final DeckBackend backend;
  final Set<DeckCapability> capabilities;
  final DeckInputCoordinator input;
  final Map<
    (DeckControllerHandle, DeckControllerType, DeckActionId),
    Future<DeckGlyph>
  >
  _glyphCache = {};

  static Future<FlutterDeck> initialize({
    DeckBackend? backend,
    DeckActionCatalog? catalog,
  }) async {
    final selected = backend ?? SteamDeckBackend();
    final result = await selected.initialize(
      catalog ?? DeckActionCatalog.empty,
    );
    final failure = result.failure;
    if (failure != null) throw failure;
    return FlutterDeck._(selected, result.capabilities!);
  }

  ValueListenable<DeckInputSnapshot> get snapshots => input.snapshotListenable;

  Future<DeckGlyph> glyphFor(DeckActionId action) async {
    final controller = input.snapshot.activeController;
    if (controller == null) return DeckGlyph.generic;
    return _glyphCache.putIfAbsent((
      controller.handle,
      controller.type,
      action,
    ), () => backend.glyphFor(controller.handle, action));
  }

  void invalidateGlyphs() => _glyphCache.clear();

  Future<DeckTextEntryResult> showTextEntry(DeckTextEntryRequest request) =>
      backend.showTextEntry(request);

  Future<void> dispose() async {
    input.dispose();
    await backend.shutdown();
  }
}
