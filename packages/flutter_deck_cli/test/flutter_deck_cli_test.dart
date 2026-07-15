import 'dart:io';

import 'package:flutter_deck_cli/flutter_deck_cli.dart';
import 'package:test/test.dart';

const validManifest = '''
action_sets:
  menu:
    digital:
      confirm: Confirm
      cancel:
        label: Back
  gameplay:
    analog:
      move:
        label: Move
        mode: joystick_move
    digital:
      fire: Fire
''';

void main() {
  test('generates deterministic matching artifacts', () {
    final manifest = DeckManifestParser().parse(validManifest);
    final generator = DeckActionGenerator();
    final first = generator.generate(validManifest, manifest);
    final second = generator.generate(validManifest, manifest);

    expect(first.dartSource, second.dartSource);
    expect(first.vdfSource, second.vdfSource);
    expect(first.dartSource, contains(first.digest));
    expect(first.vdfSource, contains(first.digest));
    expect(first.dartSource, contains('DeckActions'));
    expect(first.vdfSource, contains('joystick_move'));
  });

  test('invalid mode reports a source location', () {
    expect(
      () => DeckManifestParser().parse(
        validManifest.replaceFirst('joystick_move', 'invalid'),
      ),
      throwsA(
        isA<DeckManifestException>()
            .having((error) => error.line, 'line', isNotNull)
            .having((error) => error.message, 'message', contains('invalid')),
      ),
    );
  });

  test('VDF contains one actions block and direct digital bindings', () {
    final generated = DeckActionGenerator().generate(
      validManifest,
      DeckManifestParser().parse(validManifest),
    );
    expect(
      RegExp(r'^  "actions"$', multiLine: true).allMatches(generated.vdfSource),
      hasLength(1),
    );
    expect(
      generated.vdfSource,
      contains('"confirm"\n          "#Action_confirm"'),
    );
  });

  test('CLI generates files and detects stale output', () async {
    final project = Directory.systemTemp.createTempSync('flutter_deck_cli_');
    addTearDown(() => project.deleteSync(recursive: true));
    File('${project.path}/flutter_deck.yaml').writeAsStringSync(validManifest);
    Directory('${project.path}/linux').createSync();

    expect(await runFlutterDeckCli(['generate'], workingDirectory: project), 0);
    expect(
      DeckProjectValidator().validate(project, requireSdk: false).hasErrors,
      isFalse,
    );
    File(
      '${project.path}/flutter_deck.yaml',
    ).writeAsStringSync('$validManifest\n');
    expect(
      DeckProjectValidator().validate(project, requireSdk: false).hasErrors,
      isTrue,
    );
  });

  test('bundle validation and staging preserve deterministic contents', () {
    final root = Directory.systemTemp.createTempSync('flutter_deck_bundle_');
    addTearDown(() => root.deleteSync(recursive: true));
    final bundle = Directory('${root.path}/bundle')..createSync();
    Directory('${bundle.path}/data').createSync();
    Directory('${bundle.path}/lib').createSync();
    Directory('${bundle.path}/steam_input').createSync();
    File(
      '${bundle.path}/lib/libflutter_deck_plugin.so',
    ).writeAsStringSync('lib');
    File('${bundle.path}/steam_input/actions.vdf').writeAsStringSync('actions');
    final executable = File('${bundle.path}/deck_arena')
      ..writeAsBytesSync(const [0x7f, 0x45, 0x4c, 0x46]);
    Process.runSync('chmod', ['+x', executable.path]);

    final report = DeckProjectValidator().validateBundle(bundle);
    expect(
      report.diagnostics.where(
        (diagnostic) => diagnostic.message.contains('missing'),
      ),
      isEmpty,
    );

    final first = Directory('${root.path}/first');
    final second = Directory('${root.path}/second');
    DeckPackager().stage(bundle: bundle, destination: first);
    DeckPackager().stage(bundle: bundle, destination: second);
    final firstFiles =
        first
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => file.path.substring(first.path.length))
            .toList()
          ..sort();
    final secondFiles =
        second
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => file.path.substring(second.path.length))
            .toList()
          ..sort();
    expect(firstFiles, secondFiles);
    expect(executable.existsSync(), isTrue);
  });
}
