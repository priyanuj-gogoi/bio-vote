import 'dart:io';

import 'package:args/args.dart';
import 'package:bio_vote/evm_server.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('host', defaultsTo: '127.0.0.1', help: 'Bind address')
    ..addOption('port', abbr: 'p', defaultsTo: '8000', help: 'HTTP port')
    ..addOption('data-dir', help: 'Database and vault directory')
    ..addOption('web-dir', help: 'Static web console directory')
    ..addFlag('help', abbr: 'h', negatable: false);

  final args = parser.parse(arguments);
  if (args['help'] as bool) {
    stdout
      ..writeln('Bio-Vote Dart Server')
      ..writeln(parser.usage);
    return;
  }

  final appRoot = Directory.current.path;
  final defaultData = p.join(appRoot, '.data');
  final defaultWeb = p.join(appRoot, 'web');

  final dataDir = Directory(
    (args['data-dir'] as String?) ??
        Platform.environment['BIO_VOTE_DATA_DIR'] ??
        defaultData,
  );
  final webDir = Directory((args['web-dir'] as String?) ?? defaultWeb);
  final host = args['host'] as String;
  final port = int.parse(args['port'] as String);

  final adminTokenOverride = Platform.environment['BIO_VOTE_ADMIN_TOKEN'];
  final serverApp = await EvmServerApp.create(
    dataDir: dataDir,
    webDir: webDir,
    adminTokenOverride: adminTokenOverride,
  );

  final bound = await serverApp.serve(
    address: InternetAddress(host),
    port: port,
  );

  stdout
    ..writeln('Bio-Vote Server running on http://$host:${bound.port}')
    ..writeln('Data vault: ${dataDir.path}')
    ..writeln('Web console: ${webDir.path}');
  if (serverApp.adminToken != null) {
    final source = adminTokenOverride != null && adminTokenOverride.isNotEmpty
        ? 'BIO_VOTE_ADMIN_TOKEN'
        : p.join(dataDir.path, 'admin_token.txt');
    stdout.writeln(
      'Initial setup token for remote setup ($source): ${serverApp.adminToken}',
    );
  }

  Future<void> shutdown(ProcessSignal signal) async {
    stdout.writeln('\nShutting down Bio-Vote server...');
    await serverApp.close();
    exit(0);
  }

  ProcessSignal.sigint.watch().listen(shutdown);
  if (!Platform.isWindows) {
    ProcessSignal.sigterm.watch().listen(shutdown);
  }
}
