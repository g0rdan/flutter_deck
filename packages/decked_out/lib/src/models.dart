import 'dart:collection';
import 'dart:ui' show Offset;

extension type const DeckControllerHandle(int value) {}

extension type const DeckActionSetId(String value) {}

sealed class DeckActionId {
  const DeckActionId(this.value, this.actionSet);

  final String value;
  final DeckActionSetId actionSet;

  String get qualifiedName => '${actionSet.value}.$value';

  @override
  bool operator ==(Object other) =>
      other is DeckActionId &&
      runtimeType == other.runtimeType &&
      value == other.value &&
      actionSet == other.actionSet;

  @override
  int get hashCode => Object.hash(runtimeType, value, actionSet);
}

final class DeckDigitalActionId extends DeckActionId {
  const DeckDigitalActionId(super.value, super.actionSet);
}

final class DeckAnalogActionId extends DeckActionId {
  const DeckAnalogActionId(super.value, super.actionSet);
}

enum DeckControllerType {
  unknown,
  steamDeck,
  steamController,
  xbox,
  playStation,
  switchPro,
  generic,
}

enum DeckCapability { steamInput, glyphs, haptics, textEntry }

enum DeckInitializationFailureCode {
  unsupportedPlatform,
  nativeLibraryMissing,
  steamClientUnavailable,
  invalidAppId,
  steamInputUnavailable,
  unknown,
}

final class DeckInitializationFailure implements Exception {
  const DeckInitializationFailure(this.code, this.message);

  final DeckInitializationFailureCode code;
  final String message;

  @override
  String toString() => 'DeckInitializationFailure(${code.name}): $message';
}

final class DeckInitializationResult {
  DeckInitializationResult.success(Set<DeckCapability> capabilities)
    : capabilities = Set.unmodifiable(capabilities),
      failure = null;

  const DeckInitializationResult.failure(this.failure) : capabilities = null;

  final Set<DeckCapability>? capabilities;
  final DeckInitializationFailure? failure;

  bool get isSuccess => failure == null;
}

final class DeckController {
  const DeckController({required this.handle, required this.type});

  final DeckControllerHandle handle;
  final DeckControllerType type;

  @override
  bool operator ==(Object other) =>
      other is DeckController && handle == other.handle && type == other.type;

  @override
  int get hashCode => Object.hash(handle, type);
}

final class DeckActionCatalog {
  DeckActionCatalog({
    required Iterable<DeckActionSetId> actionSets,
    required Iterable<DeckDigitalActionId> digitalActions,
    required Iterable<DeckAnalogActionId> analogActions,
  }) : actionSets = List.unmodifiable(actionSets),
       digitalActions = List.unmodifiable(digitalActions),
       analogActions = List.unmodifiable(analogActions);

  final List<DeckActionSetId> actionSets;
  final List<DeckDigitalActionId> digitalActions;
  final List<DeckAnalogActionId> analogActions;

  static final empty = DeckActionCatalog(
    actionSets: const [],
    digitalActions: const [],
    analogActions: const [],
  );
}

final class DeckAnalogValue {
  const DeckAnalogValue(this.x, [this.y = 0]);

  final double x;
  final double y;

  DeckAnalogValue get normalized =>
      DeckAnalogValue(x.clamp(-1.0, 1.0), y.clamp(-1.0, 1.0));

  Offset get offset => Offset(x, y);

  static const zero = DeckAnalogValue(0);
}

final class DeckDigitalState {
  const DeckDigitalState({
    required this.isPressed,
    this.justPressed = false,
    this.justReleased = false,
  });

  final bool isPressed;
  final bool justPressed;
  final bool justReleased;
}

final class DeckGlyph {
  const DeckGlyph({
    required this.label,
    this.assetPath,
    this.isFallback = false,
  });

  final String label;
  final String? assetPath;
  final bool isFallback;

  static const generic = DeckGlyph(label: '?', isFallback: true);
}

final class DeckHapticRequest {
  DeckHapticRequest({required double intensity, required Duration duration})
    : intensity = intensity.clamp(0, 1),
      duration = duration > const Duration(seconds: 2)
          ? const Duration(seconds: 2)
          : duration;

  final double intensity;
  final Duration duration;
}

enum DeckOperationResult { completed, unsupported, failed }

final class DeckTextEntryRequest {
  const DeckTextEntryRequest({
    required this.description,
    this.initialText = '',
    this.maxLength = 64,
    this.secret = false,
  });

  final String description;
  final String initialText;
  final int maxLength;
  final bool secret;
}

sealed class DeckTextEntryResult {
  const DeckTextEntryResult();
}

final class DeckTextEntryAccepted extends DeckTextEntryResult {
  const DeckTextEntryAccepted(this.text);

  final String text;
}

final class DeckTextEntryCancelled extends DeckTextEntryResult {
  const DeckTextEntryCancelled();
}

final class DeckBackendFrame {
  DeckBackendFrame({
    required Iterable<DeckController> controllers,
    required Map<DeckControllerHandle, DeckActionSetId> activeActionSets,
    required Map<DeckDigitalActionId, bool> digitalValues,
    required Map<DeckAnalogActionId, DeckAnalogValue> analogValues,
    this.overlayActive = false,
  }) : controllers = List.unmodifiable(controllers),
       activeActionSets = UnmodifiableMapView(Map.of(activeActionSets)),
       digitalValues = UnmodifiableMapView(Map.of(digitalValues)),
       analogValues = UnmodifiableMapView(
         analogValues.map((key, value) => MapEntry(key, value.normalized)),
       );

  final List<DeckController> controllers;
  final Map<DeckControllerHandle, DeckActionSetId> activeActionSets;
  final Map<DeckDigitalActionId, bool> digitalValues;
  final Map<DeckAnalogActionId, DeckAnalogValue> analogValues;
  final bool overlayActive;
}
