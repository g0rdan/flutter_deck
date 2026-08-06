import 'dart:io';

Future<void> main() async {
  final checks = <(String, List<String>, String)>[
    ('flutter', ['analyze'], '.'),
    ('flutter', ['test'], 'packages/decked_out'),
    ('dart', ['test'], 'packages/decked_out_cli'),
    ('flutter', ['test'], 'packages/decked_out_flame'),
    ('flutter', ['test'], 'examples/deck_arena'),
  ];
  for (final (executable, arguments, directory) in checks) {
    stdout.writeln('> $executable ${arguments.join(' ')} ($directory)');
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: directory,
      mode: ProcessStartMode.inheritStdio,
    );
    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      stderr.writeln('Check failed with exit code $exitCode');
      exit(exitCode);
    }
  }
}
