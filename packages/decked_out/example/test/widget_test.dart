import 'package:decked_out/decked_out.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('example backend initializes', () async {
    final runtime = await DeckedOut.initialize(backend: MockDeckBackend());
    expect(runtime.capabilities, isNotEmpty);
    await runtime.dispose();
  });
}
