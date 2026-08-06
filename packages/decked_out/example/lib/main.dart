import 'package:flutter/material.dart';
import 'package:decked_out/decked_out.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final runtime = await DeckedOut.initialize(backend: MockDeckBackend());
  runApp(MaterialApp(home: _Example(runtime: runtime)));
}

class _Example extends StatelessWidget {
  const _Example({required this.runtime});

  final DeckedOut runtime;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text('Decked Out: ${runtime.capabilities.length} capabilities'),
    ),
  );
}
