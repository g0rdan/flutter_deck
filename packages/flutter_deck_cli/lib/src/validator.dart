import 'dart:io';

import 'package:path/path.dart' as p;

import 'generator.dart';
import 'manifest.dart';

enum DeckDiagnosticSeverity { error, warning, info }

final class DeckDiagnostic {
  const DeckDiagnostic(this.severity, this.message);

  final DeckDiagnosticSeverity severity;
  final String message;
}

final class DeckValidationReport {
  const DeckValidationReport(this.diagnostics);

  final List<DeckDiagnostic> diagnostics;
  bool get hasErrors => diagnostics.any(
    (diagnostic) => diagnostic.severity == DeckDiagnosticSeverity.error,
  );
}

final class DeckProjectValidator {
  DeckProjectValidator({
    DeckManifestParser? parser,
    DeckActionGenerator? generator,
  }) : _parser = parser ?? DeckManifestParser(),
       _generator = generator ?? DeckActionGenerator();

  final DeckManifestParser _parser;
  final DeckActionGenerator _generator;

  DeckValidationReport validate(Directory project, {bool requireSdk = true}) {
    final diagnostics = <DeckDiagnostic>[];
    final manifestFile = File(p.join(project.path, 'flutter_deck.yaml'));
    if (!manifestFile.existsSync()) {
      return const DeckValidationReport([
        DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'Missing flutter_deck.yaml',
        ),
      ]);
    }
    try {
      final source = manifestFile.readAsStringSync();
      final generated = _generator.generate(source, _parser.parse(source));
      _checkDigest(
        File(p.join(project.path, 'lib/generated/deck_actions.dart')),
        generated.digest,
        diagnostics,
      );
      _checkDigest(
        File(p.join(project.path, 'steam_input/actions.vdf')),
        generated.digest,
        diagnostics,
      );
    } on DeckManifestException catch (error) {
      diagnostics.add(DeckDiagnostic(DeckDiagnosticSeverity.error, '$error'));
    }

    final linux = Directory(p.join(project.path, 'linux'));
    if (!linux.existsSync()) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'Flutter Linux platform files are missing',
        ),
      );
    }
    final appId = File(p.join(project.path, 'steam_appid.txt'));
    if (!appId.existsSync()) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.warning,
          'steam_appid.txt is absent; this is expected for shipping depots but required for local Steam development',
        ),
      );
    } else if (int.tryParse(appId.readAsStringSync().trim()) == null) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'steam_appid.txt must contain a numeric Steam App ID',
        ),
      );
    }
    if (requireSdk) _validateSdk(diagnostics);
    diagnostics.add(
      const DeckDiagnostic(
        DeckDiagnosticSeverity.info,
        'Project validation does not assign a Steam Deck compatibility rating',
      ),
    );
    return DeckValidationReport(diagnostics);
  }

  DeckValidationReport validateBundle(Directory bundle) {
    final diagnostics = <DeckDiagnostic>[];
    if (!bundle.existsSync()) {
      return const DeckValidationReport([
        DeckDiagnostic(DeckDiagnosticSeverity.error, 'Bundle does not exist'),
      ]);
    }
    for (final directory in ['data', 'lib']) {
      if (!Directory(p.join(bundle.path, directory)).existsSync()) {
        diagnostics.add(
          DeckDiagnostic(
            DeckDiagnosticSeverity.error,
            'Bundle is missing $directory/',
          ),
        );
      }
    }
    final entities = bundle.listSync(followLinks: false);
    final executable = entities.whereType<File>().where((file) {
      final stat = file.statSync();
      return stat.mode & 0x49 != 0;
    }).firstOrNull;
    if (executable == null) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'Bundle has no executable launch file',
        ),
      );
    } else {
      final fileResult = Process.runSync('file', [executable.path]);
      final description = '${fileResult.stdout}';
      if (fileResult.exitCode == 0 &&
          !description.contains('x86-64') &&
          !description.contains('x86_64')) {
        diagnostics.add(
          DeckDiagnostic(
            DeckDiagnosticSeverity.error,
            'Launch executable is not Linux x86-64: ${description.trim()}',
          ),
        );
      }
      if (Platform.isLinux) {
        final ldd = Process.runSync('ldd', [executable.path]);
        final dependencies = '${ldd.stdout}\n${ldd.stderr}';
        if (dependencies.contains('not found')) {
          diagnostics.add(
            DeckDiagnostic(
              DeckDiagnosticSeverity.error,
              'Bundle has unresolved dynamic dependencies:\n$dependencies',
            ),
          );
        }
      }
    }
    final nativeLibrary = File(
      p.join(bundle.path, 'lib', 'libflutter_deck_plugin.so'),
    );
    if (!nativeLibrary.existsSync()) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'Bundle is missing lib/libflutter_deck_plugin.so',
        ),
      );
    }
    final actionManifest = File(
      p.join(bundle.path, 'steam_input', 'actions.vdf'),
    );
    if (!actionManifest.existsSync()) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'Bundle is missing steam_input/actions.vdf',
        ),
      );
    }
    return DeckValidationReport(diagnostics);
  }

  void _checkDigest(
    File file,
    String expected,
    List<DeckDiagnostic> diagnostics,
  ) {
    if (!file.existsSync() || !file.readAsStringSync().contains(expected)) {
      diagnostics.add(
        DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          '${p.relative(file.path)} is missing or stale; run flutter_deck generate',
        ),
      );
    }
  }

  void _validateSdk(List<DeckDiagnostic> diagnostics) {
    final sdk = Platform.environment['STEAMWORKS_SDK'];
    if (sdk == null || sdk.isEmpty) {
      diagnostics.add(
        const DeckDiagnostic(
          DeckDiagnosticSeverity.error,
          'STEAMWORKS_SDK is not set',
        ),
      );
      return;
    }
    for (final relative in [
      'public/steam/steam_api.h',
      'redistributable_bin/linux64/libsteam_api.so',
    ]) {
      if (!File(p.join(sdk, relative)).existsSync()) {
        diagnostics.add(
          DeckDiagnostic(
            DeckDiagnosticSeverity.error,
            'Steamworks SDK is missing $relative',
          ),
        );
      }
    }
  }
}
