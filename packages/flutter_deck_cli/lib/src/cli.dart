import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'generator.dart';
import 'manifest.dart';
import 'packager.dart';
import 'validator.dart';

Future<int> runFlutterDeckCli(
  List<String> arguments, {
  Directory? workingDirectory,
  StringSink? stdoutSink,
  StringSink? stderrSink,
}) async {
  final out = stdoutSink ?? stdout;
  final err = stderrSink ?? stderr;
  final project = workingDirectory ?? Directory.current;
  final parser = ArgParser()
    ..addCommand('generate')
    ..addCommand('validate')
    ..addCommand(
      'package',
      ArgParser()
        ..addOption('bundle', mandatory: true)
        ..addOption('output', defaultsTo: 'dist/depot'),
    );
  ArgResults result;
  try {
    result = parser.parse(arguments);
  } on FormatException catch (error) {
    err.writeln(error.message);
    return 64;
  }
  final command = result.command;
  if (command == null) {
    out.writeln('Usage: flutter_deck <generate|validate|package>');
    return 64;
  }
  try {
    switch (command.name) {
      case 'generate':
        _generate(project);
        out.writeln('Generated Dart and Steam Input action artifacts.');
        return 0;
      case 'validate':
        final report = DeckProjectValidator().validate(project);
        _writeReport(report, out, err);
        return report.hasErrors ? 1 : 0;
      case 'package':
        final bundle = Directory(
          p.normalize(p.join(project.path, command.option('bundle')!)),
        );
        final report = DeckProjectValidator().validateBundle(bundle);
        _writeReport(report, out, err);
        if (report.hasErrors) return 1;
        final destination = Directory(
          p.normalize(p.join(project.path, command.option('output')!)),
        );
        DeckPackager().stage(bundle: bundle, destination: destination);
        out.writeln('Staged depot at ${destination.path}');
        return 0;
    }
  } on Object catch (error) {
    err.writeln(error);
    return 1;
  }
  return 64;
}

void _generate(Directory project) {
  final source = File(
    p.join(project.path, 'flutter_deck.yaml'),
  ).readAsStringSync();
  final artifacts = DeckActionGenerator().generate(
    source,
    DeckManifestParser().parse(source),
  );
  final dartFile = File(p.join(project.path, 'lib/generated/deck_actions.dart'))
    ..parent.createSync(recursive: true);
  dartFile.writeAsStringSync(artifacts.dartSource);
  final vdfFile = File(p.join(project.path, 'steam_input/actions.vdf'))
    ..parent.createSync(recursive: true);
  vdfFile.writeAsStringSync(artifacts.vdfSource);
}

void _writeReport(DeckValidationReport report, StringSink out, StringSink err) {
  for (final diagnostic in report.diagnostics) {
    final line = '${diagnostic.severity.name}: ${diagnostic.message}';
    if (diagnostic.severity == DeckDiagnosticSeverity.error) {
      err.writeln(line);
    } else {
      out.writeln(line);
    }
  }
}
