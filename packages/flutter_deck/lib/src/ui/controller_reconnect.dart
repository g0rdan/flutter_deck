import 'package:flutter/material.dart';

import '../runtime.dart';

class DeckControllerReconnect extends StatelessWidget {
  const DeckControllerReconnect({
    required this.runtime,
    required this.child,
    this.message = 'Controller disconnected',
    this.onExit,
    super.key,
  });

  final FlutterDeck runtime;
  final Widget child;
  final String message;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: runtime.snapshots,
    builder: (context, snapshot, _) {
      if (snapshot.controllers.isNotEmpty) return child;
      return FocusScope(
        autofocus: true,
        canRequestFocus: true,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.gamepad_outlined, size: 48),
                const SizedBox(height: 16),
                Text(message, style: Theme.of(context).textTheme.titleLarge),
                if (onExit != null) ...[
                  const SizedBox(height: 20),
                  TextButton.icon(
                    autofocus: true,
                    onPressed: onExit,
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Exit'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
