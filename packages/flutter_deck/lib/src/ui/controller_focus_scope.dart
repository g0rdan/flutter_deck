import 'package:flutter/material.dart';

import '../models.dart';
import '../runtime.dart';

class DeckControllerFocusScope extends StatefulWidget {
  const DeckControllerFocusScope({
    required this.runtime,
    required this.up,
    required this.down,
    required this.left,
    required this.right,
    required this.confirm,
    required this.cancel,
    required this.child,
    this.onConfirm,
    this.onCancel,
    super.key,
  });

  final FlutterDeck runtime;
  final DeckDigitalActionId up;
  final DeckDigitalActionId down;
  final DeckDigitalActionId left;
  final DeckDigitalActionId right;
  final DeckDigitalActionId confirm;
  final DeckDigitalActionId cancel;
  final Widget child;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  State<DeckControllerFocusScope> createState() =>
      _DeckControllerFocusScopeState();
}

class _DeckControllerFocusScopeState extends State<DeckControllerFocusScope> {
  @override
  void initState() {
    super.initState();
    widget.runtime.snapshots.addListener(_handleInput);
  }

  @override
  void didUpdateWidget(DeckControllerFocusScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.runtime != widget.runtime) {
      oldWidget.runtime.snapshots.removeListener(_handleInput);
      widget.runtime.snapshots.addListener(_handleInput);
    }
  }

  void _handleInput() {
    final snapshot = widget.runtime.input.snapshot;
    TraversalDirection? direction;
    if (snapshot.justPressed(widget.up)) {
      direction = TraversalDirection.up;
    }
    if (snapshot.justPressed(widget.down)) {
      direction = TraversalDirection.down;
    }
    if (snapshot.justPressed(widget.left)) {
      direction = TraversalDirection.left;
    }
    if (snapshot.justPressed(widget.right)) {
      direction = TraversalDirection.right;
    }
    if (direction != null) {
      FocusManager.instance.primaryFocus?.focusInDirection(direction);
    }
    if (snapshot.justPressed(widget.confirm)) {
      final callback = widget.onConfirm;
      if (callback != null) {
        callback();
      } else {
        final focusContext = FocusManager.instance.primaryFocus?.context;
        if (focusContext != null) {
          final buttonAction = Actions.maybeFind<ButtonActivateIntent>(
            focusContext,
          );
          if (buttonAction != null) {
            Actions.maybeInvoke(focusContext, const ButtonActivateIntent());
          } else {
            Actions.maybeInvoke(focusContext, const ActivateIntent());
          }
        }
      }
    }
    if (snapshot.justPressed(widget.cancel)) {
      widget.onCancel?.call();
    }
  }

  @override
  void dispose() {
    widget.runtime.snapshots.removeListener(_handleInput);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    child: FocusScope(autofocus: true, child: widget.child),
  );
}

Future<T?> showDeckDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) async {
  final previousFocus = FocusManager.instance.primaryFocus;
  final result = await showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: builder,
  );
  if (previousFocus?.canRequestFocus ?? false) {
    previousFocus!.requestFocus();
  }
  return result;
}
