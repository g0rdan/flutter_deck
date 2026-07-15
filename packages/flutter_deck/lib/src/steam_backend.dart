import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'backend.dart';
import 'models.dart';

final class SteamDeckBackend implements DeckBackend {
  SteamDeckBackend({DynamicLibrary? library}) : _providedLibrary = library;

  final DynamicLibrary? _providedLibrary;
  late _SteamDeckBindings _bindings;
  DeckActionCatalog _catalog = DeckActionCatalog.empty;
  final Map<DeckControllerHandle, DeckActionSetId> _activeSets = {};
  bool _initialized = false;

  @override
  Future<DeckInitializationResult> initialize(DeckActionCatalog catalog) async {
    if (!Platform.isLinux && _providedLibrary == null) {
      return const DeckInitializationResult.failure(
        DeckInitializationFailure(
          DeckInitializationFailureCode.unsupportedPlatform,
          'The Steamworks backend is available on Linux only',
        ),
      );
    }
    try {
      _bindings = _SteamDeckBindings(
        _providedLibrary ?? DynamicLibrary.open('libflutter_deck_plugin.so'),
      );
    } on Object catch (error) {
      return DeckInitializationResult.failure(
        DeckInitializationFailure(
          DeckInitializationFailureCode.nativeLibraryMissing,
          'Could not load libflutter_deck_plugin.so: $error',
        ),
      );
    }
    _catalog = catalog;
    final status = _bindings.initialize();
    if (status != 0) {
      return DeckInitializationResult.failure(
        DeckInitializationFailure(
          status == 2
              ? DeckInitializationFailureCode.steamInputUnavailable
              : DeckInitializationFailureCode.steamClientUnavailable,
          _bindings.lastError().toDartString(),
        ),
      );
    }
    _initialized = true;
    return DeckInitializationResult.success(DeckCapability.values.toSet());
  }

  @override
  Future<void> shutdown() async {
    if (_initialized) _bindings.shutdown();
    _initialized = false;
  }

  @override
  DeckBackendFrame poll() {
    if (!_initialized) return _emptyFrame;
    _bindings.runFrame();
    final controllers = <DeckController>[];
    final digital = <DeckDigitalActionId, bool>{};
    final analog = <DeckAnalogActionId, DeckAnalogValue>{};
    final count = _bindings.controllerCount();
    for (var index = 0; index < count; index += 1) {
      final handle = DeckControllerHandle(_bindings.controllerHandle(index));
      controllers.add(
        DeckController(handle: handle, type: _controllerType(index)),
      );
      final set = _activeSets[handle];
      if (set == null) continue;
      for (final action in _catalog.digitalActions.where(
        (action) => action.actionSet == set,
      )) {
        using((arena) {
          final setName = set.value.toNativeUtf8(allocator: arena);
          final actionName = action.value.toNativeUtf8(allocator: arena);
          digital[action] =
              _bindings.digital(handle.value, setName, actionName) > 0;
        });
      }
      for (final action in _catalog.analogActions.where(
        (action) => action.actionSet == set,
      )) {
        using((arena) {
          final setName = set.value.toNativeUtf8(allocator: arena);
          final actionName = action.value.toNativeUtf8(allocator: arena);
          final x = arena<Float>();
          final y = arena<Float>();
          if (_bindings.analog(handle.value, setName, actionName, x, y) > 0) {
            analog[action] = DeckAnalogValue(x.value, y.value).normalized;
          }
        });
      }
    }
    return DeckBackendFrame(
      controllers: controllers,
      activeActionSets: _activeSets,
      digitalValues: digital,
      analogValues: analog,
      overlayActive: _bindings.overlayActive() > 0,
    );
  }

  DeckControllerType _controllerType(int index) =>
      switch (_bindings.controllerType(index)) {
        1 => DeckControllerType.steamDeck,
        2 => DeckControllerType.steamController,
        3 => DeckControllerType.xbox,
        4 => DeckControllerType.playStation,
        5 => DeckControllerType.switchPro,
        6 => DeckControllerType.generic,
        _ => DeckControllerType.unknown,
      };

  @override
  DeckOperationResult activateActionSet(
    DeckControllerHandle controller,
    DeckActionSetId actionSet,
  ) => using((arena) {
    final result = _bindings.activateActionSet(
      controller.value,
      actionSet.value.toNativeUtf8(allocator: arena),
    );
    if (result > 0) {
      _activeSets[controller] = actionSet;
      return DeckOperationResult.completed;
    }
    return _initialized
        ? DeckOperationResult.failed
        : DeckOperationResult.unsupported;
  });

  @override
  Future<DeckGlyph> glyphFor(
    DeckControllerHandle controller,
    DeckActionId action,
  ) async => using((arena) {
    final path = _bindings.glyph(
      controller.value,
      action.actionSet.value.toNativeUtf8(allocator: arena),
      action.value.toNativeUtf8(allocator: arena),
      action is DeckDigitalActionId ? 1 : 0,
    );
    if (path == nullptr) return DeckGlyph.generic;
    final value = path.toDartString();
    return value.isEmpty
        ? DeckGlyph.generic
        : DeckGlyph(label: action.value, assetPath: value);
  });

  @override
  DeckOperationResult haptic(
    DeckControllerHandle controller,
    DeckHapticRequest request,
  ) {
    final result = _bindings.haptic(
      controller.value,
      request.intensity,
      request.duration.inMilliseconds,
    );
    if (result <= 0) return DeckOperationResult.unsupported;
    Timer(request.duration, () {
      if (_initialized) _bindings.haptic(controller.value, 0, 0);
    });
    return DeckOperationResult.completed;
  }

  @override
  Future<DeckTextEntryResult> showTextEntry(
    DeckTextEntryRequest request,
  ) async {
    final started = using(
      (arena) => _bindings.showTextEntry(
        request.description.toNativeUtf8(allocator: arena),
        request.initialText.toNativeUtf8(allocator: arena),
        request.maxLength,
        request.secret ? 1 : 0,
      ),
    );
    if (started == 0) return const DeckTextEntryCancelled();
    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      _bindings.runFrame();
      final status = _bindings.textEntryStatus();
      if (status == 0) continue;
      if (status < 0) return const DeckTextEntryCancelled();
      final length = _bindings.textEntryLength();
      final buffer = calloc<Char>(length + 1);
      try {
        if (_bindings.copyTextEntry(buffer, length + 1) == 0) {
          return const DeckTextEntryCancelled();
        }
        return DeckTextEntryAccepted(buffer.cast<Utf8>().toDartString());
      } finally {
        calloc.free(buffer);
      }
    }
  }

  static final _emptyFrame = DeckBackendFrame(
    controllers: const [],
    activeActionSets: const {},
    digitalValues: const {},
    analogValues: const {},
    overlayActive: false,
  );
}

final class _SteamDeckBindings {
  _SteamDeckBindings(this.library)
    : initialize = library.lookupFunction<Int Function(), int Function()>(
        'flutter_deck_initialize',
      ),
      lastError = library
          .lookupFunction<Pointer<Utf8> Function(), Pointer<Utf8> Function()>(
            'flutter_deck_last_error',
          ),
      shutdown = library.lookupFunction<Void Function(), void Function()>(
        'flutter_deck_shutdown',
      ),
      runFrame = library.lookupFunction<Void Function(), void Function()>(
        'flutter_deck_run_frame',
      ),
      controllerCount = library.lookupFunction<Int Function(), int Function()>(
        'flutter_deck_controller_count',
      ),
      controllerHandle = library
          .lookupFunction<Uint64 Function(Int), int Function(int)>(
            'flutter_deck_controller_handle',
          ),
      controllerType = library
          .lookupFunction<Int Function(Int), int Function(int)>(
            'flutter_deck_controller_type',
          ),
      activateActionSet = library
          .lookupFunction<
            Int Function(Uint64, Pointer<Utf8>),
            int Function(int, Pointer<Utf8>)
          >('flutter_deck_activate_action_set'),
      digital = library
          .lookupFunction<
            Int Function(Uint64, Pointer<Utf8>, Pointer<Utf8>),
            int Function(int, Pointer<Utf8>, Pointer<Utf8>)
          >('flutter_deck_digital'),
      analog = library
          .lookupFunction<
            Int Function(
              Uint64,
              Pointer<Utf8>,
              Pointer<Utf8>,
              Pointer<Float>,
              Pointer<Float>,
            ),
            int Function(
              int,
              Pointer<Utf8>,
              Pointer<Utf8>,
              Pointer<Float>,
              Pointer<Float>,
            )
          >('flutter_deck_analog'),
      glyph = library
          .lookupFunction<
            Pointer<Utf8> Function(Uint64, Pointer<Utf8>, Pointer<Utf8>, Int),
            Pointer<Utf8> Function(int, Pointer<Utf8>, Pointer<Utf8>, int)
          >('flutter_deck_glyph'),
      haptic = library
          .lookupFunction<
            Int Function(Uint64, Double, Int),
            int Function(int, double, int)
          >('flutter_deck_haptic'),
      showTextEntry = library
          .lookupFunction<
            Int Function(Pointer<Utf8>, Pointer<Utf8>, Int, Int),
            int Function(Pointer<Utf8>, Pointer<Utf8>, int, int)
          >('flutter_deck_show_text_entry'),
      textEntryStatus = library.lookupFunction<Int Function(), int Function()>(
        'flutter_deck_text_entry_status',
      ),
      textEntryLength = library.lookupFunction<Int Function(), int Function()>(
        'flutter_deck_text_entry_length',
      ),
      copyTextEntry = library
          .lookupFunction<
            Int Function(Pointer<Char>, Int),
            int Function(Pointer<Char>, int)
          >('flutter_deck_copy_text_entry'),
      overlayActive = library.lookupFunction<Int Function(), int Function()>(
        'flutter_deck_overlay_active',
      );

  final DynamicLibrary library;
  final int Function() initialize;
  final Pointer<Utf8> Function() lastError;
  final void Function() shutdown;
  final void Function() runFrame;
  final int Function() controllerCount;
  final int Function(int) controllerHandle;
  final int Function(int) controllerType;
  final int Function(int, Pointer<Utf8>) activateActionSet;
  final int Function(int, Pointer<Utf8>, Pointer<Utf8>) digital;
  final int Function(
    int,
    Pointer<Utf8>,
    Pointer<Utf8>,
    Pointer<Float>,
    Pointer<Float>,
  )
  analog;
  final Pointer<Utf8> Function(int, Pointer<Utf8>, Pointer<Utf8>, int) glyph;
  final int Function(int, double, int) haptic;
  final int Function(Pointer<Utf8>, Pointer<Utf8>, int, int) showTextEntry;
  final int Function() textEntryStatus;
  final int Function() textEntryLength;
  final int Function(Pointer<Char>, int) copyTextEntry;
  final int Function() overlayActive;
}
