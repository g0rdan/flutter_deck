import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('example backend initializes', () async {
    final runtime = await FlutterDeck.initialize(backend: MockDeckBackend());
    expect(runtime.capabilities, isNotEmpty);
    await runtime.dispose();
  });
}
