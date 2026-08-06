import 'backend.dart';
import 'models.dart';

final class MockDeckBackend implements DeckBackend {
  MockDeckBackend({
    Iterable<DeckController> controllers = const [],
    this.textEntryHandler,
    this.glyphHandler,
    this.supportsHaptics = true,
  }) : _controllers = List.of(controllers);

  final List<DeckController> _controllers;
  final Map<DeckControllerHandle, DeckActionSetId> _actionSets = {};
  final Map<DeckDigitalActionId, bool> _digitalValues = {};
  final Map<DeckAnalogActionId, DeckAnalogValue> _analogValues = {};
  final List<DeckHapticRequest> hapticRequests = [];
  final Future<DeckTextEntryResult> Function(DeckTextEntryRequest request)?
  textEntryHandler;
  final Future<DeckGlyph> Function(
    DeckControllerHandle controller,
    DeckActionId action,
  )?
  glyphHandler;
  final bool supportsHaptics;

  int pollCount = 0;
  bool initialized = false;
  bool overlayActive = false;

  List<DeckController> get controllers => List.unmodifiable(_controllers);

  void connect(DeckController controller) {
    _controllers.removeWhere((item) => item.handle == controller.handle);
    _controllers.add(controller);
  }

  void disconnect(DeckControllerHandle handle) {
    _controllers.removeWhere((controller) => controller.handle == handle);
    _actionSets.remove(handle);
  }

  void setDigital(DeckDigitalActionId action, {required bool pressed}) {
    _digitalValues[action] = pressed;
  }

  void setAnalog(DeckAnalogActionId action, DeckAnalogValue value) {
    _analogValues[action] = value.normalized;
  }

  @override
  Future<DeckInitializationResult> initialize(DeckActionCatalog catalog) async {
    initialized = true;
    return DeckInitializationResult.success(DeckCapability.values.toSet());
  }

  @override
  Future<void> shutdown() async {
    initialized = false;
  }

  @override
  DeckBackendFrame poll() {
    pollCount += 1;
    return DeckBackendFrame(
      controllers: _controllers,
      activeActionSets: _actionSets,
      digitalValues: _digitalValues,
      analogValues: _analogValues,
      overlayActive: overlayActive,
    );
  }

  @override
  DeckOperationResult activateActionSet(
    DeckControllerHandle controller,
    DeckActionSetId actionSet,
  ) {
    if (!_controllers.any((item) => item.handle == controller)) {
      return DeckOperationResult.failed;
    }
    _actionSets[controller] = actionSet;
    return DeckOperationResult.completed;
  }

  @override
  Future<DeckGlyph> glyphFor(
    DeckControllerHandle controller,
    DeckActionId action,
  ) async {
    final handler = glyphHandler;
    return handler == null
        ? DeckGlyph(label: action.value.toUpperCase(), isFallback: true)
        : handler(controller, action);
  }

  @override
  DeckOperationResult haptic(
    DeckControllerHandle controller,
    DeckHapticRequest request,
  ) {
    if (!supportsHaptics) return DeckOperationResult.unsupported;
    if (!_controllers.any((item) => item.handle == controller)) {
      return DeckOperationResult.failed;
    }
    hapticRequests.add(request);
    return DeckOperationResult.completed;
  }

  @override
  Future<DeckTextEntryResult> showTextEntry(
    DeckTextEntryRequest request,
  ) async {
    final handler = textEntryHandler;
    return handler == null ? const DeckTextEntryCancelled() : handler(request);
  }
}
