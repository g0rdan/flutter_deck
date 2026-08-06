// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:decked_out/decked_out.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('mock backend initialization', (WidgetTester tester) async {
    final runtime = await DeckedOut.initialize(backend: MockDeckBackend());
    expect(runtime.capabilities, contains(DeckCapability.steamInput));
    await runtime.dispose();
  });
}
