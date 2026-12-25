import 'dart:io';

import 'package:ixora_mock_server/ixora_mock_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_static/shelf_static.dart';

/// dart run bin/server.dart [--port 5000] [--web ../build/web]
Future<void> main(List<String> args) async {
  String? opt(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final port = int.tryParse(opt('--port') ?? '') ?? 5000;
  final web = opt('--web');
  final mock = IxoraMockServer();

  Handler handler = mock.handler;
  if (web != null) {
    final files = createStaticHandler(web, defaultDocument: 'index.html');
    // API and hub paths go to the mock; everything else is the web app.
    handler = (req) {
      final p = req.url.path;
      if (p.startsWith('api/') || p.startsWith('readsHub')) return mock.handler(req);
      return files(req);
    };
  }

  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  stdout.writeln('Ixora mock server on http://localhost:${server.port}');
  stdout.writeln('  REST   /api/...   SignalR /readsHub (RecieveData every second)');
  stdout.writeln('  Logins admin / Admin@2026   operator / Operator@2026');
  if (web != null) stdout.writeln('  Web app served from $web');
}
