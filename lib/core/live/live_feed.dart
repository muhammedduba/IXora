import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/models.dart';

enum FeedStatus { idle, connecting, live, reconnecting, offline }

/// A source of raw `RecieveData` payloads.
abstract class LiveFeed {
  Stream<Map<String, dynamic>> get frames;
  Stream<FeedStatus> get status;
  Future<void> connect(String hubUrl);
  Future<void> disconnect();
}

/// App-wide live data: one connection to the hub, shared by every page,
/// with a short rolling window for charts and the full session for export.
class LiveHub {
  LiveHub(this._feed);

  final LiveFeed _feed;
  final _frames = StreamController<LiveFrame>.broadcast();
  final ValueNotifier<FeedStatus> status = ValueNotifier(FeedStatus.idle);
  StreamSubscription<Map<String, dynamic>>? _sub;
  StreamSubscription<FeedStatus>? _statusSub;

  static const window = 60;
  static const keepForExport = 20000;

  final List<LiveFrame> recent = [];
  final List<LiveFrame> session = [];
  LiveFrame? get latest => recent.isEmpty ? null : recent.last;

  Stream<LiveFrame> get frames => _frames.stream;

  Future<void> start(String hubUrl) async {
    await stop();
    _sub = _feed.frames.listen((raw) => add(LiveFrame.fromJson(raw)));
    _statusSub = _feed.status.listen((s) => status.value = s);
    status.value = FeedStatus.connecting;
    try {
      await _feed.connect(hubUrl);
    } catch (_) {
      status.value = FeedStatus.offline;
    }
  }

  /// Feeds a frame in (also used by tests and screenshots).
  void add(LiveFrame f) {
    recent.add(f);
    if (recent.length > window) recent.removeAt(0);
    session.add(f);
    if (session.length > keepForExport) session.removeAt(0);
    if (status.value != FeedStatus.live) status.value = FeedStatus.live;
    _frames.add(f);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    await _statusSub?.cancel();
    _sub = null;
    _statusSub = null;
    await _feed.disconnect();
    status.value = FeedStatus.idle;
  }

  void clear() {
    recent.clear();
    session.clear();
  }
}
