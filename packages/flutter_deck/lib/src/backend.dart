import 'models.dart';

abstract interface class DeckBackend {
  Future<DeckInitializationResult> initialize(DeckActionCatalog catalog);

  Future<void> shutdown();

  DeckBackendFrame poll();

  DeckOperationResult activateActionSet(
    DeckControllerHandle controller,
    DeckActionSetId actionSet,
  );

  Future<DeckGlyph> glyphFor(
    DeckControllerHandle controller,
    DeckActionId action,
  );

  DeckOperationResult haptic(
    DeckControllerHandle controller,
    DeckHapticRequest request,
  );

  Future<DeckTextEntryResult> showTextEntry(DeckTextEntryRequest request);
}
