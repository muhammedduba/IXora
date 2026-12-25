import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:ixora_garphs_hexabitz_mk/core/api/api_client.dart';
import 'package:ixora_garphs_hexabitz_mk/core/design/motion.dart';
import 'package:ixora_garphs_hexabitz_mk/core/di/di.dart';
import 'package:ixora_garphs_hexabitz_mk/core/live/live_feed.dart';
import 'package:ixora_garphs_hexabitz_mk/core/models/models.dart';
import 'package:ixora_garphs_hexabitz_mk/core/session/session.dart';
import 'package:ixora_garphs_hexabitz_mk/core/session/storage.dart';
import 'package:ixora_mock_server/ixora_mock_server.dart';
import 'package:shelf/shelf.dart' as shelf;

/// Sends Dio requests straight into the mock server's handler — the app's
/// real request code runs, the mock server's real routes answer.
class InProcessAdapter implements HttpClientAdapter {
  InProcessAdapter(this.handler);
  final shelf.Handler handler;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final body = requestStream == null ? <int>[] : await requestStream.expand((c) => c).toList();
    final req = shelf.Request(
      o.method,
      o.uri,
      headers: {for (final e in o.headers.entries) e.key: '${e.value}'},
      body: body,
    );
    final res = await handler(req);
    final bytes = await res.read().expand((c) => c).toList();
    return ResponseBody.fromBytes(Uint8List.fromList(bytes), res.statusCode, headers: {
      for (final e in res.headers.entries) e.key: [e.value],
    });
  }

  @override
  void close({bool force = false}) {}
}

class MemoryStorage extends Storage {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> remove(String key) async => data.remove(key);
}

/// Feed that does nothing on its own; tests push frames into the hub.
class QuietFeed implements LiveFeed {
  final _f = StreamController<Map<String, dynamic>>.broadcast();
  final _s = StreamController<FeedStatus>.broadcast();
  @override
  Stream<Map<String, dynamic>> get frames => _f.stream;
  @override
  Stream<FeedStatus> get status => _s.stream;
  @override
  Future<void> connect(String hubUrl) async {}
  @override
  Future<void> disconnect() async {}
}

class Harness {
  Harness._(this.server);
  final IxoraMockServer server;
  IxoraSimulator get sim => server.simulator;

  static Future<Harness> create({DateTime Function()? clock}) async {
    final server = IxoraMockServer(simulator: IxoraSimulator(clock: clock));
    final client = ApiClient()..adapterOverride = InProcessAdapter(server.handler);
    await setupServices(feed: QuietFeed(), client: client, storage: MemoryStorage());
    Reveal.skip = true;
    return Harness._(server);
  }

  /// Signs in as the demo admin without going through the form.
  void signInAsAdmin() {
    sl<Session>().client = ClientModel(userId: 1, username: 'admin', firstName: 'Lina', lastName: 'Haddad', userRole: 1, token: 'demo');
  }

  /// Fills the hub with [count] seconds of readings ending at [end].
  void fillLive({required DateTime end, int count = 50}) {
    final hub = sl<LiveHub>();
    hub.clear();
    for (var i = count - 1; i >= 0; i--) {
      final t = end.subtract(Duration(seconds: i));
      hub.add(LiveFrame.fromJson(sim.frame(t), receivedAt: t));
    }
  }
}

Future<void> loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await loader.load();
  }

  await family('Plex', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  await family('PlexMono', ['assets/fonts/PlexMono-500.ttf', 'assets/fonts/PlexMono-600.ttf']);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/home/claude/flutter';
  await family('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}
