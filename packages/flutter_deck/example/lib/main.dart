import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final runtime = await FlutterDeck.initialize(backend: MockDeckBackend());
  runApp(MaterialApp(home: _Example(runtime: runtime)));
}

class _Example extends StatelessWidget {
  const _Example({required this.runtime});

  final FlutterDeck runtime;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text('Flutter Deck: ${runtime.capabilities.length} capabilities'),
    ),
  );
}
