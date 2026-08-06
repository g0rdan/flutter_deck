import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'backend.dart';
import 'models.dart';

final class DeckInputSnapshot {
  DeckInputSnapshot({
    required this.frameToken,
    required Iterable<DeckController> controllers,
    required Map<DeckControllerHandle, DeckActionSetId> activeActionSets,
    required Map<DeckDigitalActionId, DeckDigitalState> digitalStates,
    required Map<DeckAnalogActionId, DeckAnalogValue> analogValues,
    this.overlayActive = false,
  }) : controllers = List.unmodifiable(controllers),
       activeActionSets = UnmodifiableMapView(Map.of(activeActionSets)),
       digitalStates = UnmodifiableMapView(Map.of(digitalStates)),
       analogValues = UnmodifiableMapView(Map.of(analogValues));

  factory DeckInputSnapshot.empty() => DeckInputSnapshot(
    frameToken: -1,
    controllers: const [],
    activeActionSets: const {},
    digitalStates: const {},
    analogValues: const {},
    overlayActive: false,
  );

  final int frameToken;
  final List<DeckController> controllers;
  final Map<DeckControllerHandle, DeckActionSetId> activeActionSets;
  final Map<DeckDigitalActionId, DeckDigitalState> digitalStates;
  final Map<DeckAnalogActionId, DeckAnalogValue> analogValues;
  final bool overlayActive;

  DeckController? get activeController => controllers.firstOrNull;

  bool isPressed(DeckDigitalActionId action) =>
      digitalStates[action]?.isPressed ?? false;

  bool justPressed(DeckDigitalActionId action) =>
      digitalStates[action]?.justPressed ?? false;

  bool justReleased(DeckDigitalActionId action) =>
      digitalStates[action]?.justReleased ?? false;

  DeckAnalogValue analog(DeckAnalogActionId action) =>
      analogValues[action] ?? DeckAnalogValue.zero;
}

final class DeckInputCoordinator {
  DeckInputCoordinator(this._backend)
    : _snapshot = DeckInputSnapshot.empty(),
      snapshotListenable = ValueNotifier(DeckInputSnapshot.empty());

  final DeckBackend _backend;
  DeckInputSnapshot _snapshot;
  bool _notificationScheduled = false;
  final ValueNotifier<DeckInputSnapshot> snapshotListenable;

  DeckInputSnapshot get snapshot => _snapshot;

  DeckInputSnapshot update(int frameToken) {
    if (snapshot.frameToken == frameToken) return snapshot;

    final previous = snapshot;
    final frame = _backend.poll();
    final actions = <DeckDigitalActionId>{
      ...previous.digitalStates.keys,
      ...frame.digitalValues.keys,
    };
    final states = <DeckDigitalActionId, DeckDigitalState>{};
    for (final action in actions) {
      final wasPressed = previous.isPressed(action);
      final isPressed = frame.digitalValues[action] ?? false;
      states[action] = DeckDigitalState(
        isPressed: isPressed,
        justPressed: !wasPressed && isPressed,
        justReleased: wasPressed && !isPressed,
      );
    }

    final next = DeckInputSnapshot(
      frameToken: frameToken,
      controllers: frame.controllers,
      activeActionSets: frame.activeActionSets,
      digitalStates: states,
      analogValues: frame.analogValues,
      overlayActive: frame.overlayActive,
    );
    _snapshot = next;
    _publishSnapshot();
    return next;
  }

  void _publishSnapshot() {
    final scheduler = _schedulerBinding;
    if (scheduler?.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      if (_notificationScheduled) return;
      _notificationScheduled = true;
      scheduler!.addPostFrameCallback((_) {
        _notificationScheduled = false;
        snapshotListenable.value = _snapshot;
      });
      return;
    }
    snapshotListenable.value = _snapshot;
  }

  SchedulerBinding? get _schedulerBinding {
    try {
      return SchedulerBinding.instance;
    } on FlutterError {
      // Core input tests and tooling can run without a Flutter binding.
      return null;
    }
  }

  DeckOperationResult activateActionSet(
    DeckControllerHandle controller,
    DeckActionSetId actionSet,
  ) => _backend.activateActionSet(controller, actionSet);

  void dispose() => snapshotListenable.dispose();
}
