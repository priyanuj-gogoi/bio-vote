import 'dart:io';

import 'package:args/args.dart';

Future<bool> _runStep(
  String label,
  String executable,
  List<String> args,
) async {
  stdout.writeln('\n==> $label ($executable ${args.join(' ')})');
  final proc = await Process.start(
    executable,
    args,
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  final code = await proc.exitCode;
  if (code == 0) {
    stdout.writeln('PASS: $label');
    return true;
  }
  stderr.writeln('FAIL: $label (exit $code)');
  return false;
}

Future<bool> _hasCommand(String name) async {
  try {
    final res = await Process.run(
      name,
      const ['version'],
      runInShell: Platform.isWindows,
    );
    return res.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag(
      'firmware',
      negatable: false,
      help: 'Require running Toit firmware analysis and tests.',
    )
    ..addFlag(
      'skip-firmware',
      negatable: false,
      help: 'Skip Toit firmware analysis and tests even if toit is installed.',
    )
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Show usage information.',
    );

  final args = parser.parse(arguments);
  if (args['help'] as bool) {
    stdout
      ..writeln('Bio-Vote Verification Runner')
      ..writeln(parser.usage);
    return;
  }

  final steps = <(String, String, List<String>)>[
    ('Dart analyze', 'dart', ['analyze']),
    ('Server unit tests', 'dart', ['test']),
    ('Protocol tests', 'dart', ['test', 'packages/bio_vote_protocol']),
    ('Serial tests', 'dart', ['test', 'packages/bio_vote_serial']),
    ('Integration tests', 'dart', ['test', 'integration_test']),
  ];

  final requireFirmware = args['firmware'] as bool;
  final skipFirmware = args['skip-firmware'] as bool;
  if (!skipFirmware) {
    if (await _hasCommand('toit')) {
      steps
        ..add((
          'Firmware analyze',
          'toit',
          [
            'analyze',
            '--project-root',
            'firmware',
            'firmware/src/main.toit',
            'firmware/test/all_tests.toit',
          ],
        ))
        ..add((
          'Firmware tests',
          'toit',
          ['run', '--project-root', 'firmware', 'firmware/test/all_tests.toit'],
        ));
    } else if (requireFirmware) {
      stderr.writeln('FAIL: --firmware specified but `toit` was not found.');
      exit(1);
    } else {
      stdout.writeln('NOTE: `toit` not found on PATH; skipping firmware.');
    }
  }

  var failures = 0;
  for (final step in steps) {
    final ok = await _runStep(step.$1, step.$2, step.$3);
    if (!ok) failures++;
  }

  stdout.writeln('\nSummary: ${steps.length - failures}/${steps.length} passed');
  if (failures > 0) exit(1);
}
